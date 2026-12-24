# MAKI ADVENTURE – Godot 4.8 / Monde 1 : Le village des Hautes Terres

Le projet Godot isolé démarre sur `res://scenes/world1_hautes_terres_3d.tscn`.

## Scène et scripts actifs

- `scenes/world1_hautes_terres_3d.tscn` : joueur, caméra, parcours, environnement et HUD.
- `scenes/maki_rig_3d.tscn` : racine du modèle procédural de Maki.
- `scripts/maki_corridor_3d.gd` : déplacement, saut, sprint, attaque et compteurs.
- `scripts/maki_rig_3d.gd` : silhouette de Maki, satroka avec détails de tressage, foulard, lamba rouge, sac d'aventure, sangle, queue rayée et animation de marche/attaque.
- `scripts/corridor_course_3d.gd` : sol continu jouable, plateformes latérales, caisses, blocs ?, récompenses, checkpoints, respawn et projectile ARME.
- `scripts/world1_art_pass.gd` : marché de bananes détaillé, maison en briques et tuiles, grand baobab, ravinala, bananiers, hibiscus, rochers, rizières en terrasses, montagnes, nuages, village lointain, zébu animé et caméléon animé.
- `scripts/corridor_camera_3d.gd` : caméra troisième personne avec cadrage élargi.
- `scripts/hautes_terres_env.gd` : ciel, lumière, ambiance et brouillard.
- `scripts/hud_tactile_3d.gd` : HUD agrandi, compteurs et commandes tactiles disposés selon l'image de référence.

## Commandes

- ZQSD / flèches : déplacement.
- Espace : saut.
- Shift : sprint.
- J ou F : attaque au corps-à-corps des caisses proches situées devant Maki.
- K ou E : projectile ARME, qui peut casser une caisse.
- Échap ou bouton pause : pause.
- Sur écran tactile : croix directionnelle, SAUT, ATTAQUE, ARME et SPRINT.

## Parcours et collisions

Le chemin central est continu afin d'éviter les trous involontaires entre les segments. Les plateformes latérales sont plus hautes et facultatives : elles accueillent des caisses, des blocs ? et des pièces. Le joueur peut y accéder en sautant. Les plateformes utilisent des collisions physiques ; les objets à ramasser utilisent des zones Area3D.

Les récompenses des blocs ? rebondissent avant de reprendre leur animation flottante. Les checkpoints mettent à jour la position de réapparition. Le projectile ARME a une durée de vie limitée et détruit les caisses qu'il touche.

## Limites de validation

Les décors et le personnage sont encore construits avec des meshes procéduraux : ils ne remplacent pas des modèles 3D sculptés, des textures peintes ni un rig d'animation professionnel. Les textures de sol et d'herbe utilisent un bruit procédural léger.

Les modifications sont enregistrées sur la branche `feature/godot-hautes-terres-3d`. L'éditeur et le moteur Godot 4.8 ne sont pas disponibles dans l'environnement d'exécution de cette session : aucune compilation, exécution de scène, vérification de warnings, mesure de FPS ou export Android ne peut donc être déclarée réussie ici. Avant toute fusion vers `main`, ouvrir le projet dans Godot 4.8 et vérifier l'onglet Output ainsi que les collisions et commandes sur PC et Android.


## Dernière passe visuelle

La scène comprend désormais des couches de nuages, un village lointain, des bananiers, davantage de végétation au bord du parcours et un Maki avec lamba rouge et satroka détaillé. Le HUD a été redimensionné pour rapprocher sa composition de la référence. Ces éléments sont générés en GDScript et restent des modèles procéduraux : ils ne sont pas encore des illustrations ou modèles PBR de qualité finale. La validation visuelle exacte nécessite un lancement dans Godot 4.8.
