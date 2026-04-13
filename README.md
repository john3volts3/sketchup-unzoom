# UnZoom — SketchUp Plugin

Progressive camera pullback along the view axis with mouse-centered reframing.

[Version francaise ci-dessous / French version below](#unzoom--plugin-sketchup)

## Features

- **Proportional pullback**: the camera moves back relative to the distance of the object you are looking at (raycast), not by a fixed amount.
- **Mouse recentering**: after each pullback, the view pans so the 3D point under the mouse cursor returns to its original screen position — similar to SketchUp's scroll wheel behavior.
- **Zoom extents limit**: the unzoom stops automatically when the entire model is visible. At this point, further triggers recenter the view on the mouse cursor instead.
- **Configurable tool switch**: choose which tool activates after UnZoom (Zoom Window, Orbit, Selection, or no change).
- **Persistent settings**: all parameters are saved between sessions via SketchUp preferences.
- **Toolbar**: two buttons — UnZoom and Settings.
- **Undoable**: Ctrl+Z reverts the camera move.

## Installation

### Method 1 — RBZ (recommended)

1. Download `unzoom.rbz` from the [Releases](../../releases) page.
2. In SketchUp: **Window > Extension Manager > Install Extension**.
3. Select the `.rbz` file.
4. Restart SketchUp.

### Method 2 — Manual

Copy `unzoom.rb` and the `unzoom/` folder to your SketchUp Plugins folder:

- **Windows**: `%APPDATA%/SketchUp/SketchUp <version>/SketchUp/Plugins/`
- **macOS**: `~/Library/Application Support/SketchUp <version>/SketchUp/Plugins/`

## Usage

1. **Extensions > UnZoom > UnZoom** or click the toolbar button.
2. The camera pulls back proportionally to what you see on screen.
3. When the entire model is visible, the view recenters on the mouse cursor instead.

### Settings

**Extensions > UnZoom > Settings** or the toolbar gear button:

| Parameter | Default | Description |
|-----------|---------|-------------|
| Pullback factor | 1.5 | Distance multiplier on each trigger |
| Tool after UnZoom | Zoom Window | Tool activated after pullback: None, Orbit, Zoom Window, or Selection |

## Compatibility

- SketchUp 2014 to 2026 (Ruby 2.0+).
- Mouse recentering uses Windows API (Fiddle). On other platforms, recentering is silently skipped.

## License

MIT

---

# UnZoom — Plugin SketchUp

Recul progressif de la camera le long de l'axe de visee avec recentrage sur la souris.

## Fonctionnalites

- **Recul proportionnel** : la camera recule proportionnellement a la distance de l'objet regarde (raycast), pas d'un montant fixe.
- **Recentrage souris** : apres chaque recul, la vue se deplace pour que le point 3D sous la souris revienne a sa position ecran d'origine — comme le comportement de la molette SketchUp.
- **Limite zoom extents** : le dezoom s'arrete automatiquement quand le modele entier est visible. Au-dela, le recentrage sur la souris continue.
- **Choix d'outil** : choisir quel outil s'active apres le UnZoom (Zoom Window, Orbite, Selection, ou aucun changement).
- **Parametres persistants** : tous les reglages sont sauvegardes entre les sessions.
- **Barre d'outils** : deux boutons — UnZoom et Settings.
- **Annulable** : Ctrl+Z annule le deplacement de la camera.

## Installation

### Methode 1 — RBZ (recommande)

1. Telecharger `unzoom.rbz` depuis la page [Releases](../../releases).
2. Dans SketchUp : **Fenetre > Gestionnaire d'extensions > Installer l'extension**.
3. Selectionner le fichier `.rbz`.
4. Redemarrer SketchUp.

### Methode 2 — Manuelle

Copier `unzoom.rb` et le dossier `unzoom/` dans le dossier Plugins de SketchUp :

- **Windows** : `%APPDATA%/SketchUp/SketchUp <version>/SketchUp/Plugins/`
- **macOS** : `~/Library/Application Support/SketchUp <version>/SketchUp/Plugins/`

## Utilisation

1. **Extensions > UnZoom > UnZoom** ou cliquer sur le bouton de la barre d'outils.
2. La camera recule proportionnellement a ce que vous voyez a l'ecran.
3. Quand le modele entier est visible, la vue se recentre sur la souris.

### Parametres

**Extensions > UnZoom > Settings** ou le bouton engrenage de la barre d'outils :

| Parametre | Defaut | Description |
|-----------|--------|-------------|
| Pullback factor | 1.5 | Multiplicateur de distance a chaque declenchement |
| Tool after UnZoom | Zoom Window | Outil active apres le recul : None, Orbit, Zoom Window ou Selection |

## Compatibilite

- SketchUp 2014 a 2026 (Ruby 2.0+).
- Le recentrage souris utilise l'API Windows (Fiddle). Sur les autres plateformes, le recentrage est ignore silencieusement.

## Licence

MIT
