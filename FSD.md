# FSD — UnZoom

## Description

Plugin SketchUp qui recule la camera le long de son axe de visee proportionnellement a la distance de l'objet regarde (raycast), avec recentrage sur la position de la souris et limite automatique au zoom extents.

## Fonctionnement

1. L'utilisateur declenche UnZoom via le menu **Extensions > UnZoom > UnZoom** ou le bouton toolbar.
2. Un raycast au centre de l'ecran mesure la distance a l'objet regarde.
3. La camera recule de `distance * (factor_init - 1)` le long de `camera.direction`.
4. Un second raycast sous la souris (position Windows via Fiddle) identifie le point 3D pointe.
5. Apres le recul, la vue est pannee pour que le point sous la souris revienne a sa position ecran d'origine (effet de recentrage comme la molette SketchUp).
6. Si le recul depasse l'equivalent du zoom extents, la camera se cale automatiquement sur le zoom extents.
7. Au zoom max, si la souris est sur un objet, un recentrage progressif vers le centre de l'ecran est effectue (sans recul supplementaire).
8. Apres chaque recul, l'outil configure dans les parametres est active.

## Parametres (configurables via la fenetre Settings)

| Parametre         | Defaut       | Description                                       |
|-------------------|--------------|---------------------------------------------------|
| Pullback factor   | 1.5          | Multiplicateur de distance a chaque appel         |
| Tool after UnZoom | Zoom Window  | Choix : No change, Orbit, Zoom Window, Selection  |

Les parametres sont persistants entre les sessions (registre Windows via `Sketchup.write_default`).

## Entrees

- Declenchement par menu Extensions > UnZoom > UnZoom, ou bouton toolbar.
- Position de la souris dans le viewport (lecture automatique via Windows API).

## Sorties

- Deplacement de la camera (position eye et target modifiees).
- Recentrage de la vue sur la position de la souris.
- Activation de l'outil choisi dans les parametres.
- Operation undoable (Ctrl+Z).

## Interface

- **Menu** : Extensions > UnZoom > UnZoom / Parametres
- **Toolbar** : barre "UnZoom" avec 2 boutons (UnZoom + Parametres)
- **Fenetre Settings** : `UI.inputbox` avec 2 champs dont une liste deroulante

## Compatibilite

- SketchUp 2014 a 2026 (Ruby 2.0+).
- Le recentrage souris utilise Fiddle (Windows). Si indisponible, le recentrage est ignore silencieusement.

## Limitations

- Recentrage souris : Windows uniquement (Fiddle + user32.dll).
- Le plugin ne gere pas le mode camera parallele differemment du mode perspective.
- L'estimation de l'offset viewport (barres d'outils) est approximative.

## Version

2.2.0 — Recul proportionnel, recentrage souris, limite zoom extents, toolbar, parametres persistants.
