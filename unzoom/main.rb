module UnZoom

  # Valeurs par defaut (ecrasees par les preferences utilisateur)
  DEFAULTS = {
    'factor_init'  => 1.5,
    'factor_accel' => 1.15,
    'factor_max'   => 5.0,
    'reset_delay'  => 0.4,
    'tool_after'   => 'Zoom Window'
  }

  TOOL_CHOICES = ['No change', 'Orbit', 'Zoom Window', 'Selection']

  TOOL_ACTIONS = {
    'Orbit'       => 'selectOrbitTool:',
    'Zoom Window' => 'selectZoomWindowTool:',
    'Selection'   => 'selectSelectionTool:'
  }

  # -----------------------------------------------------------------
  # Position souris dans le viewport (Windows via Fiddle)
  # Retourne [vx, vy] en coordonnees viewport, ou nil si indisponible
  # -----------------------------------------------------------------
  def self.mouse_viewport_pos(view)
    require 'fiddle'
    require 'fiddle/import'

    # GetCursorPos → position ecran
    buf = "\0" * 8
    user32 = Fiddle.dlopen('user32')
    get_cp = Fiddle::Function.new(
      user32['GetCursorPos'],
      [Fiddle::TYPE_VOIDP], Fiddle::TYPE_INT
    )
    return nil if get_cp.call(buf) == 0
    sx, sy = buf.unpack('ll')

    # ScreenToClient sur la fenetre active → coordonnees client
    get_fw = Fiddle::Function.new(
      user32['GetForegroundWindow'],
      [], Fiddle::TYPE_UINTPTR_T
    )
    hwnd = get_fw.call
    return nil if hwnd == 0

    buf2 = [sx, sy].pack('ll')
    s2c = Fiddle::Function.new(
      user32['ScreenToClient'],
      [Fiddle::TYPE_UINTPTR_T, Fiddle::TYPE_VOIDP], Fiddle::TYPE_INT
    )
    return nil if s2c.call(hwnd, buf2) == 0
    cx, cy = buf2.unpack('ll')

    # Estimation de l'offset vertical (menus + toolbars)
    # Le viewport ne commence pas a y=0 du client.
    # On calcule l'offset a partir de la hauteur client vs viewport.
    get_cr = Fiddle::Function.new(
      user32['GetClientRect'],
      [Fiddle::TYPE_UINTPTR_T, Fiddle::TYPE_VOIDP], Fiddle::TYPE_INT
    )
    rect_buf = "\0" * 16
    get_cr.call(hwnd, rect_buf)
    _left, _top, client_w, client_h = rect_buf.unpack('llll')

    vp_w = view.vpwidth
    vp_h = view.vpheight

    # L'offset horizontal est generalement centre ou nul
    offset_x = (client_w - vp_w) / 2
    offset_y = client_h - vp_h  # le viewport est en bas de la zone client

    vx = cx - offset_x
    vy = cy - offset_y

    # Verifier que la souris est dans le viewport
    if vx >= 0 && vx < vp_w && vy >= 0 && vy < vp_h
      return [vx, vy]
    end

    nil
  rescue
    nil
  end

  # -----------------------------------------------------------------
  # Chargement des preferences (registre Windows / plist macOS)
  # -----------------------------------------------------------------
  def self.load_prefs
    @factor_init  = Sketchup.read_default('UnZoom', 'factor_init',  DEFAULTS['factor_init']).to_f
    @factor_accel = Sketchup.read_default('UnZoom', 'factor_accel', DEFAULTS['factor_accel']).to_f
    @factor_max   = Sketchup.read_default('UnZoom', 'factor_max',   DEFAULTS['factor_max']).to_f
    @reset_delay  = Sketchup.read_default('UnZoom', 'reset_delay',  DEFAULTS['reset_delay']).to_f
    @tool_after   = Sketchup.read_default('UnZoom', 'tool_after',   DEFAULTS['tool_after']).to_s
    @factor = @factor_init
  end

  def self.save_prefs
    Sketchup.write_default('UnZoom', 'factor_init',  @factor_init)
    Sketchup.write_default('UnZoom', 'factor_accel', @factor_accel)
    Sketchup.write_default('UnZoom', 'factor_max',   @factor_max)
    Sketchup.write_default('UnZoom', 'reset_delay',  @reset_delay)
    Sketchup.write_default('UnZoom', 'tool_after',   @tool_after)
  end

  # -----------------------------------------------------------------
  # Dialogue de parametres
  # -----------------------------------------------------------------
  def self.show_settings
    prompts  = ['Initial factor', 'Acceleration', 'Max factor', 'Reset delay (s)', 'Tool after UnZoom']
    defaults = [@factor_init, @factor_accel, @factor_max, @reset_delay, @tool_after]
    dropdowns = ['', '', '', '', TOOL_CHOICES.join('|')]

    result = UI.inputbox(prompts, defaults, dropdowns, 'UnZoom — Settings')
    return unless result

    @factor_init  = result[0].to_f
    @factor_accel = result[1].to_f
    @factor_max   = result[2].to_f
    @reset_delay  = result[3].to_f
    @tool_after   = result[4].to_s
    @factor = @factor_init

    save_prefs
  end

  # -----------------------------------------------------------------
  # Verifie si le modele entier est visible dans le viewport.
  # -----------------------------------------------------------------
  def self.model_fully_visible?(view)
    bounds = Sketchup.active_model.bounds
    return false if bounds.empty?

    vp_w = view.vpwidth
    vp_h = view.vpheight
    margin_x = vp_w * 0.05
    margin_y = vp_h * 0.05

    (0..7).each do |i|
      screen = view.screen_coords(bounds.corner(i))
      return false if screen.x < -margin_x || screen.x > vp_w + margin_x
      return false if screen.y < -margin_y || screen.y > vp_h + margin_y
    end
    true
  end

  # -----------------------------------------------------------------
  # Pan la vue pour deplacer le point sous la souris vers le centre.
  # -----------------------------------------------------------------
  def self.pan_toward_mouse(view, camera, mouse_vp, mouse_3d)
    return unless mouse_3d && mouse_vp

    eye = camera.eye
    target = camera.target
    delta_sx = (view.vpwidth / 2.0 - mouse_vp[0]) * 0.3
    delta_sy = (view.vpheight / 2.0 - mouse_vp[1]) * 0.3

    cam_right = camera.direction.cross(camera.up)
    cam_right.normalize!
    cam_up = camera.up.clone
    cam_up.normalize!

    dx = mouse_3d.x - eye.x
    dy = mouse_3d.y - eye.y
    dz = mouse_3d.z - eye.z
    d = Math.sqrt(dx * dx + dy * dy + dz * dz)

    fov_rad = camera.fov * Math::PI / 180.0
    upp = d * 2.0 * Math.tan(fov_rad / 2.0) / view.vpheight

    px = cam_right.x * delta_sx * upp + cam_up.x * delta_sy * upp
    py = cam_right.y * delta_sx * upp + cam_up.y * delta_sy * upp
    pz = cam_right.z * delta_sx * upp + cam_up.z * delta_sy * upp

    camera.set([eye.x + px, eye.y + py, eye.z + pz],
               [target.x + px, target.y + py, target.z + pz], camera.up)
  end

  # -----------------------------------------------------------------
  # Orbite la camera de 90 degres autour du centre du modele (axe Z).
  # -----------------------------------------------------------------
  def self.orbit_around_model(view, camera, direction)
    bounds = Sketchup.active_model.bounds
    return if bounds.empty?

    pivot = bounds.center
    eye = camera.eye
    up = camera.up

    rel_x = eye.x - pivot.x
    rel_y = eye.y - pivot.y
    rel_z = eye.z - pivot.z

    angle = direction * Math::PI / 2.0
    cos_a = Math.cos(angle)
    sin_a = Math.sin(angle)

    new_eye = [
      pivot.x + rel_x * cos_a - rel_y * sin_a,
      pivot.y + rel_x * sin_a + rel_y * cos_a,
      pivot.z + rel_z
    ]
    new_up = [up.x * cos_a - up.y * sin_a, up.x * sin_a + up.y * cos_a, up.z]

    camera.set(new_eye, [pivot.x, pivot.y, pivot.z], new_up)
    view.zoom_extents
  end

  # -----------------------------------------------------------------
  # Recule la camera le long de son axe de visee.
  # Multiplie la distance oeil-cible par @factor (proportionnel).
  # Les appels rapides accelerent progressivement le facteur.
  # -----------------------------------------------------------------
  def self.unzoom
    current_time = Time.now
    elapsed      = current_time - @last_call_time
    @last_call_time = current_time

    if elapsed > @reset_delay
      @factor = @factor_init
      @at_extents = false
    end

    model  = Sketchup.active_model
    view   = model.active_view
    camera = view.camera

    eye_pt = camera.eye
    dir    = camera.direction

    # --- Position souris et point 3D sous le curseur ---
    mouse_vp  = mouse_viewport_pos(view)
    mouse_3d  = nil

    if mouse_vp
      mouse_ray = view.pickray(mouse_vp[0], mouse_vp[1])
      mouse_hit = model.raytest(mouse_ray)
      mouse_3d  = mouse_hit[0] if mouse_hit
    end

    # --- Au zoom max : orbit/pan au lieu de pullback ---
    if @at_extents && mouse_vp
      model.start_operation('UnZoom', true)
      third = view.vpwidth / 3.0
      if mouse_vp[0] < third
        pan_toward_mouse(view, camera, mouse_vp, mouse_3d) if mouse_3d
        orbit_around_model(view, camera, -1)
      elsif mouse_vp[0] > third * 2
        pan_toward_mouse(view, camera, mouse_vp, mouse_3d) if mouse_3d
        orbit_around_model(view, camera, 1)
      else
        pan_toward_mouse(view, camera, mouse_vp, mouse_3d) if mouse_3d
      end
      model.commit_operation
      action = TOOL_ACTIONS[@tool_after]
      Sketchup.send_action(action) if action
      return
    end

    # --- Distance de reference (raycast centre ecran) ---
    center_ray = [eye_pt, dir]
    center_hit = model.raytest(center_ray)

    if center_hit
      hit_pt = center_hit[0]
      dx = hit_pt.x - eye_pt.x
      dy = hit_pt.y - eye_pt.y
      dz = hit_pt.z - eye_pt.z
      dist = Math.sqrt(dx * dx + dy * dy + dz * dz)
    else
      target_pt = camera.target
      dx = target_pt.x - eye_pt.x
      dy = target_pt.y - eye_pt.y
      dz = target_pt.z - eye_pt.z
      dist = Math.sqrt(dx * dx + dy * dy + dz * dz)
    end

    # --- Pullback ---
    pullback = dist * (@factor - 1.0)

    model.start_operation('UnZoom', true)

    new_eye = [
      eye_pt.x - (pullback * dir.x),
      eye_pt.y - (pullback * dir.y),
      eye_pt.z - (pullback * dir.z)
    ]
    new_target = camera.target

    # --- Recentrage sur la souris ---
    # Le point 3D sous la souris doit revenir a sa position ecran d'origine.
    # On calcule ou il se retrouve apres le pullback, puis on panne pour compenser.
    if mouse_3d && mouse_vp
      camera.set(new_eye, new_target, camera.up)

      # Position ecran du point souris apres le pullback
      new_screen = view.screen_coords(mouse_3d)
      delta_sx = mouse_vp[0] - new_screen.x
      delta_sy = mouse_vp[1] - new_screen.y

      # Convertir le delta ecran en vecteur 3D (via les axes camera)
      # On utilise deux points sur le plan focal pour avoir l'echelle
      ray_center = view.pickray(view.vpwidth / 2, view.vpheight / 2)
      ray_offset = view.pickray(view.vpwidth / 2 + 1, view.vpheight / 2)

      # Vecteurs unitaires camera (droite et haut)
      cam_right = camera.direction.cross(camera.up)
      cam_right.normalize!
      cam_up = camera.up.clone
      cam_up.normalize!

      # Echelle : combien d'unites 3D par pixel a la distance de l'objet
      mouse_dx = mouse_3d.x - new_eye[0]
      mouse_dy = mouse_3d.y - new_eye[1]
      mouse_dz = mouse_3d.z - new_eye[2]
      dist_to_mouse = Math.sqrt(mouse_dx * mouse_dx + mouse_dy * mouse_dy + mouse_dz * mouse_dz)

      # Pour une camera perspective, 1 pixel ≈ dist * 2 * tan(fov/2) / vpheight
      fov_rad = camera.fov * Math::PI / 180.0
      units_per_pixel = dist_to_mouse * 2.0 * Math.tan(fov_rad / 2.0) / view.vpheight

      # Vecteur de pan 3D
      pan_x = cam_right.x * delta_sx * units_per_pixel + cam_up.x * delta_sy * units_per_pixel
      pan_y = cam_right.y * delta_sx * units_per_pixel + cam_up.y * delta_sy * units_per_pixel
      pan_z = cam_right.z * delta_sx * units_per_pixel + cam_up.z * delta_sy * units_per_pixel

      new_eye    = [new_eye[0] + pan_x, new_eye[1] + pan_y, new_eye[2] + pan_z]
      new_target = [new_target.x + pan_x, new_target.y + pan_y, new_target.z + pan_z]
    end

    camera.set(new_eye, new_target, camera.up)

    # Si le pullback a depasse le zoom extents, se caler dessus
    if model_fully_visible?(view)
      view.zoom_extents
      @at_extents = true
    end

    model.commit_operation

    # Acceleration progressive, plafonnee
    @factor = @factor * @factor_accel
    if @factor > @factor_max
      @factor = @factor_max
    end

    action = TOOL_ACTIONS[@tool_after]
    Sketchup.send_action(action) if action
  end

  # Reset a chaque reload
  @at_extents     = false
  @last_call_time = Time.now

  # -----------------------------------------------------------------
  # Initialisation (une seule fois)
  # -----------------------------------------------------------------
  unless @loaded
    load_prefs
    @last_call_time = Time.now

    # Menu Extensions (ou Plugins pour SU 2014)
    menu_name = (Sketchup.version.to_i >= 15) ? 'Extensions' : 'Plugins'
    sub = UI.menu(menu_name).add_submenu('UnZoom')
    sub.add_item('UnZoom')   { UnZoom.unzoom }
    sub.add_item('Settings') { UnZoom.show_settings }

    # Toolbar
    icons_dir = File.join(File.dirname(__FILE__), 'icons')
    toolbar = UI::Toolbar.new('UnZoom')

    cmd_unzoom = UI::Command.new('UnZoom') { UnZoom.unzoom }
    cmd_unzoom.small_icon    = File.join(icons_dir, 'unzoom_24.png')
    cmd_unzoom.large_icon    = File.join(icons_dir, 'unzoom_24.png')
    cmd_unzoom.tooltip       = 'UnZoom'
    cmd_unzoom.status_bar_text = 'Pull camera back with acceleration'
    toolbar.add_item(cmd_unzoom)

    cmd_settings = UI::Command.new('UnZoom Settings') { UnZoom.show_settings }
    cmd_settings.small_icon    = File.join(icons_dir, 'settings_24.png')
    cmd_settings.large_icon    = File.join(icons_dir, 'settings_24.png')
    cmd_settings.tooltip       = 'UnZoom Settings'
    cmd_settings.status_bar_text = 'Configure UnZoom parameters'
    toolbar.add_item(cmd_settings)

    toolbar.show

    @loaded = true
  end

end
