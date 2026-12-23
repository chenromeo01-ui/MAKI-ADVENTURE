# MAKI ADVENTURE – Godot 4.8 / Monde 1 3D

Le projet Godot est isolé dans ce dossier et démarre sur `res://scenes/world1_hautes_terres_3d.tscn`.

## Architecture
- `scenes/world1_hautes_terres_3d.tscn` : scène principale qui assemble le joueur, le parcours, les décors, la caméra et le HUD.
- `scenes/maki_rig_3d.tscn` : apparence provisoire indépendante de la physique.
- `scripts/maki_corridor_3d.gd` : CharacterBody3D, commandes et compteurs.
- `scripts/maki_rig_3d.gd` : animation visuelle de marche/saut, queue et attaque.
- `scripts/corridor_course_3d.gd` : îlots, écarts, caisses, blocs ?, collectibles, checkpoints et respawn.
- `scripts/hautes_terres_props_3d.gd` : maisons, étal, végétation, collines, rizières, zébu et caméléon.
- `scripts/hud_tactile_3d.gd` : HUD et contrôles tactiles.

## Commandes
- ZQSD / flèches : se déplacer dans le couloir.
- Espace : saut.
- Shift : sprint.
- J ou F : attaque.
- K ou E : action arme (signal d'extension, aucun projectile inventé).
- Échap : pause.
- HUD : croix directionnelle et boutons ARME / SAUT / ATTAQUE / SPRINT.

## Collisions et performances
La capsule du joueur reste attachée au CharacterBody3D. Les plateformes et obstacles utilisent des BoxShape3D, les collectibles des SphereShape3D. Les matériaux sont créés une fois par générateur et partagés entre les instances de décor. Le rendu est configuré en Compatibility pour viser les appareils Android modestes.

## Assets de production
Les modèles actuellement générés par scripts sont des placeholders géométriques, pas des assets artistiques finaux. Le modèle Maki final peut remplacer l'enfant de `VisualPivot` en conservant le node racine `MakiRig3D` et les méthodes `update_anim()` / `play_attack()`. Les GLB des animaux, maisons et végétation pourront remplacer leurs meshes dans `hautes_terres_props_3d.gd`. Conserver séparément les collisions de jeu.

## Validation requise
Les fichiers sont committés sur la branche GitHub, mais cette exécution n'a pas lancé l'éditeur Godot ni le moteur d'export. Ouvrir `godot/project.godot` dans Godot 4.8 et vérifier l'Output avant toute fusion vers `main`.
