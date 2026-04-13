# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SketchUp plugin (Ruby) that adds an "UnZoom" command to the Extensions menu. Pulls the camera back proportionally to the distance of the object being viewed (raycast), with progressive acceleration on rapid triggers and mouse-centered reframing.

## Architecture

Standard two-file SketchUp plugin structure:

- `unzoom.rb` — Loader: declares `SketchupExtension`, registers with SketchUp Extension Manager
- `unzoom/main.rb` — Logic: camera manipulation, raycast, mouse recentering, settings, toolbar
- `unzoom/icons/` — Toolbar icons (24x24 PNG)

Module: `UnZoom`. No external dependencies beyond the SketchUp Ruby API and Windows Fiddle (for mouse position).

**Compatibility**: SketchUp 2014+ (Ruby 2.0+). No syntax newer than Ruby 2.0.

## Key mechanisms

- **Pullback distance**: raycast from camera center to find viewed object distance, then `dist * (factor_init - 1)`
- **Mouse recentering**: Windows API via Fiddle (`GetCursorPos`, `ScreenToClient`) to read mouse viewport position, then pan compensation after pullback so the 3D point under the cursor stays at its screen position
- **Zoom extents limit**: `model_fully_visible?` checks all 8 bounding box corners against viewport; snaps to `view.zoom_extents` on overshoot; at max, `pan_toward_mouse` recenters on cursor
- **Settings persistence**: `Sketchup.write_default` / `Sketchup.read_default` (Windows registry)

## Installation

Copy `unzoom.rb` and the `unzoom/` folder to the SketchUp Plugins folder, or install the `.rbz` via Extension Manager.

## Build

```powershell
Compress-Archive -Path 'unzoom.rb','unzoom' -DestinationPath 'build/unzoom.zip' -Force
Rename-Item 'build/unzoom.zip' 'unzoom.rbz' -Force
```

## Testing

No automated tests. Test manually in SketchUp via the Ruby Console:
```ruby
load 'unzoom/main.rb'
```
Then use Extensions > UnZoom from the menu. Restart SketchUp for toolbar/menu changes.
