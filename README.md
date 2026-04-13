# UnZoom — SketchUp Plugin

Progressive camera pullback along the view axis with acceleration and mouse-centered reframing.

[Version francaise ci-dessous / French version below](#unzoom--plugin-sketchup)

## Features

- **Proportional pullback**: the camera moves back relative to the distance of the object you are looking at (raycast), not by a fixed amount.
- **Acceleration**: rapid successive triggers (< 0.4 s) increase the pullback factor progressively.
- **Mouse recentering**: after each pullback, the view pans so the 3D point under the mouse cursor returns to its original screen position — similar to SketchUp's scroll wheel behavior.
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
3. Trigger again quickly for faster pullback (acceleration).
4. After a pause (> 0.4 s), the pullback resets to normal speed.

### Settings

**Extensions > UnZoom > Settings** or the toolbar gear button:

| Parameter | Default | Description |
|-----------|---------|-------------|
| Initial factor | 1.5 | Pullback multiplier on first trigger |
| Acceleration | 1.15 | Factor increase on each rapid trigger |
| Max factor | 5.0 | Maximum pullback multiplier |
| Reset delay (s) | 0.4 | Pause duration before resetting acceleration |
| Tool after UnZoom | Zoom Window | Tool activated after pullback: None, Orbit, Zoom Window, or Selection |

## Compatibility

- SketchUp 2014 to 2026 (Ruby 2.0+).
- Mouse recentering uses Windows API (Fiddle). On other platforms, recentering is silently skipped.

## License

MIT

---

# UnZoom — Plugin SketchUp

Recul progressif de la camera le long de l'axe de visee avec acceleration et recentrage sur la souris.

## Fonctionnalites

- **Recul proportionnel** : la camera recule proportionnellement a la distance de l'objet regarde (raycast), pas d'un montant fixe.
- **Acceleration** : les declenchements rapides successifs (< 0.4 s) augmentent progressivement le facteur de recul.
- **Recentrage souris** : apres chaque recul, la vue se deplace pour que le point 3D sous la souris revienne a sa position ecran d'origine — comme le comportement de la molette SketchUp.
- **Choix d'outil** : choisir quel outil s'active apres le UnZoom (Zoom Window, Orbite, Selection, ou aucun changement).
- **Parametres persistants** : tous les reglages sont sauvegardes entre les sessions.
- **Barre d'outils** : deux boutons — UnZoom et Parametres.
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
3. Declenchez rapidement pour un recul plus rapide (acceleration).
4. Apres une pause (> 0.4 s), le recul revient a la vitesse normale.

### Parametres

**Extensions > UnZoom > Parametres** ou le bouton engrenage de la barre d'outils :

| Parametre | Defaut | Description |
|-----------|--------|-------------|
| Facteur initial | 1.5 | Multiplicateur de recul au premier declenchement |
| Acceleration | 1.15 | Augmentation du facteur a chaque declenchement rapide |
| Facteur max | 5.0 | Plafond du multiplicateur de recul |
| Delai reset (s) | 0.4 | Duree de pause avant reinitialisation de l'acceleration |
| Outil apres UnZoom | Zoom Window | Outil active apres le recul : Aucun, Orbite, Zoom Window ou Selection |

## Compatibilite

- SketchUp 2014 a 2026 (Ruby 2.0+).
- Le recentrage souris utilise l'API Windows (Fiddle). Sur les autres plateformes, le recentrage est ignore silencieusement.

## Licence

MIT
