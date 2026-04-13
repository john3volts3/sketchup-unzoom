# FSD — UnZoom

## Description

Plugin SketchUp qui recule progressivement la camera le long de son axe de visee, avec un effet d'acceleration quand l'utilisateur appuie rapidement et de maniere repetee. Le recul est proportionnel a la distance de l'objet regarde (raycast), et la vue se recentre sur la position de la souris.

## Fonctionnement

1. L'utilisateur declenche UnZoom via le menu **Extensions > UnZoom > UnZoom** ou le bouton toolbar.
2. Un raycast au centre de l'ecran mesure la distance a l'objet regarde.
3. La camera recule de `distance * (factor_init - 1)` le long de `camera.direction`.
4. Un second raycast sous la souris (position Windows via Fiddle) identifie le point 3D pointe.
5. Apres le recul, la vue est pannee pour que le point sous la souris revienne a sa position ecran d'origine (effet de recentrage comme la molette SketchUp).
6. Si l'utilisateur re-declenche en moins de `reset_delay` (0.4 s), le facteur est multiplie par `factor_accel` a chaque appel (acceleration progressive).
7. Le facteur est plafonne a `factor_max`.
8. Si plus de `reset_delay` s'ecoulent entre deux appels, le facteur revient a `factor_init`.
9. Apres chaque recul, l'outil configure dans les parametres est active.

## Parametres (configurables via la fenetre Parametres)

| Parametre         | Defaut       | Description                                       |
|-------------------|--------------|---------------------------------------------------|
| Facteur initial   | 1.5          | Multiplicateur de distance au premier appel       |
| Acceleration      | 1.15         | Multiplicateur du facteur a chaque appel rapide   |
| Facteur max       | 5.0          | Plafond du facteur multiplicateur                 |
| Delai reset (s)   | 0.4          | Delai avant reinitialisation du facteur           |
| Outil apres UnZoom| Zoom Window  | Choix : Aucun changement, Orbit, Zoom Window, Selection |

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
- **Fenetre Parametres** : `UI.inputbox` avec 5 champs dont une liste deroulante

## Compatibilite

- SketchUp 2014 a 2026 (Ruby 2.0+).
- Le recentrage souris utilise Fiddle (Windows). Si indisponible, le recentrage est ignore silencieusement.

## Limitations

- Recentrage souris : Windows uniquement (Fiddle + user32.dll).
- Le plugin ne gere pas le mode camera parallele differemment du mode perspective.
- L'estimation de l'offset viewport (barres d'outils) est approximative.

## Version

2.1.0 — Recul proportionnel, recentrage souris, toolbar, parametres persistants.
