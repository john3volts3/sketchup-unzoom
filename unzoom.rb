require 'sketchup.rb'
require 'extensions.rb'

module UnZoom

  EXTENSION = SketchupExtension.new('UnZoom', File.join('unzoom', 'main'))
  EXTENSION.version     = '2.2.0'
  EXTENSION.description = 'Progressive camera pullback along view axis ' \
                          'with acceleration and mouse-centered reframing.'
  EXTENSION.creator     = 'Daniel'
  EXTENSION.copyright   = '2023-2026'

  Sketchup.register_extension(EXTENSION, true)

end
