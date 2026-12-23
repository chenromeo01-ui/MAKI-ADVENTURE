# MAKI ADVENTURE – Godot 4.8 / Monde 1

Cette version est isolée dans `godot/` afin de ne pas écraser l'ancien prototype HTML5/Capacitor du dépôt.

## Ouvrir
1. Ouvrir le dossier `godot/` dans Godot 4.8.
2. Ouvrir `project.godot`.
3. La scène principale est `res://scenes/world1_hautes_terres_3d.tscn`.
4. Lancer avec F6/F5.

## Contrôles
- ZQSD / flèches : déplacement latéral et progression dans le couloir.
- Espace : saut.
- Shift : sprint.
- J ou F : attaque (signal prêt à connecter aux animations).
- K ou E : arme (signal prêt à connecter).
- Échap : pause.
- HUD tactile : croix directionnelle, arme, saut, attaque, sprint.

## Audit des ressources
Le dépôt d'origine ne contenait aucun projet Godot, aucun GLB/GLTF et aucun modèle Maki 3D. Le niveau de cette branche est donc un prototype procédural : plateformes, maison, étal, végétation, zébu, caméléon et collectibles sont générés avec des primitives Godot. Il ne prétend pas reproduire les textures peintes ni les modèles haute fidélité de la planche de référence.

## Assets externes à brancher
Importer les modèles dans `assets/models/` et les textures dans `assets/textures/`. Remplacer uniquement les MeshInstance3D décoratifs dans `world1_hautes_terres_3d.gd`; garder les StaticBody3D et CollisionShape3D de gameplay séparés. Le modèle Maki doit être instancié sous `Maki/VisualPivot`, sans modifier le CharacterBody3D ni sa capsule de collision.

## Android
Configurer un export Android dans Godot 4.8 avec les modèles d'export Godot, Android SDK/JDK et un identifiant de package. Le workflow Capacitor historique ne compile pas ce projet Godot ; il reste inchangé volontairement.
