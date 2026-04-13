# Journal des modifications — UnZoom

## Session du 2026-04-13

### Restructuration complete v1.0 → v2.0.0

- **unzoom.rb** (ancien fichier unique) : remplace par un loader avec SketchupExtension + register_extension
- **unzoom/main.rb** : cree — logique du plugin, nettoyee et corrigee
- **FSD.md** : cree — specification fonctionnelle
- **JOURNAL.md** : cree — journal des modifications
- **CLAUDE.md** : mis a jour — nouvelle structure

#### Corrections appliquees :
- Variables de classe `@@` remplacees par des variables d'instance de module `@`
- Menu "Plugins" remplace par "Extensions" (avec fallback pour SketchUp 2014)
- Ajout de `start_operation` / `commit_operation` pour supporter le undo (Ctrl+Z)
- Guard `unless @loaded` au lieu de `file_loaded?` / `file_loaded`
- Syntaxe Ruby 2.0+ pour compatibilite SketchUp 2014 a 2026

### Recul proportionnel v2.1.0

- **unzoom/main.rb** : recul absolu (POWER) remplace par recul proportionnel (FACTOR)
  - Raycast centre ecran pour mesurer la distance a l'objet regarde
  - Le recul s'adapte automatiquement a l'echelle de ce qu'on voit

### Toolbar et parametres v2.1.0

- **unzoom/main.rb** : ajout toolbar avec 2 boutons (UnZoom + Parametres)
- **unzoom/icons/unzoom_24.png** : cree — icone bouton UnZoom
- **unzoom/icons/settings_24.png** : cree — icone bouton Parametres
- **unzoom/main.rb** : fenetre parametres via UI.inputbox (5 champs)
- **unzoom/main.rb** : persistance des preferences via Sketchup.write_default/read_default
- **unzoom/main.rb** : choix de l'outil apres UnZoom (Aucun/Orbit/Zoom Window/Selection)

### Recentrage souris v2.1.0

- **unzoom/main.rb** : ajout methode `mouse_viewport_pos` (Windows Fiddle API)
- **unzoom/main.rb** : raycast sous la souris + pan de compensation apres pullback
  - Le point 3D sous la souris revient a sa position ecran d'origine
  - Fallback silencieux si souris hors viewport ou Fiddle indisponible

### Mise a jour documentation v2.1.0

- **FSD.md** : mis a jour — reflete v2.1.0
- **JOURNAL.md** : mis a jour — historique complet de la session
- **CLAUDE.md** : mis a jour — nouvelle structure de fichiers

### Limite zoom extents + recentrage au max v2.2.0

- **unzoom/main.rb** : ajout `model_fully_visible?` — detecte si le modele entier est a l'ecran
- **unzoom/main.rb** : snap `view.zoom_extents` quand le pullback depasse la vue complete
- **unzoom/main.rb** : ajout `pan_toward_mouse` — recentrage progressif quand au zoom max
- **unzoom/main.rb** : au zoom max, si souris sur objet → recentrage seul, sinon rien

### Suppression acceleration v2.2.0

- **unzoom/main.rb** : retrait du systeme d'acceleration (factor_accel, factor_max, reset_delay)
- **unzoom/main.rb** : facteur fixe @factor_init a chaque appel
- **unzoom/main.rb** : fenetre Settings simplifiee (2 champs au lieu de 5)
- **unzoom/main.rb** : fix offset_x viewport (aligne a gauche au lieu de centre)

### Livraison v2.2.0

- **FSD.md, README.md, JOURNAL.md, CLAUDE.md** : mis a jour
- **unzoom.rb** : version 2.2.0
- Build .rbz + copie Plugins + commit + push + release GitHub
