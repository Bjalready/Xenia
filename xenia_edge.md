Ce script PowerShell (Xenia-edge.ps1) est un lanceur de jeux personnalisé (launcher) pour l'émulateur Xbox 360 Xenia Edge, conçu avec une interface rétro en texte (ASCII/ANSI) sur fond vert fluo et écriture orange en relief 3D.

Fonctionnement principal

1. Configuration portable et vérifications
	• Il détecte automatiquement son propre dossier ($PSScriptRoot) pour trouver xenia_edge.exe.
	• Il recherche vos jeux dans un dossier nommé XBLA situé au même niveau que le dossier de l'émulateur.
	• Il vérifie que l'émulateur et le dossier de jeux existent avant de continuer.
2. Détection automatique des jeux
	• Il scanne récursivement le dossier XBLA pour trouver les formats classiques (.iso, .xex, .zar, .god).
	• Il prend également en charge les jeux dématérialisés XBLA sans extension (tant qu'ils font plus de 1 Mo) en utilisant le nom du dossier parent comme titre.
3. Interface graphique en console (3D ANSI)
	• Il applique une palette de couleurs 24 bits (fond vert fluo #39FF14 et dégradés d'orange).
	• Il joue une courte animation de balayage au démarrage, puis affiche une bannière « XENIA EDGE » et la liste des jeux trouvés sur deux colonnes.
4. Lancement et raccourci de sortie
	• Lorsque vous choisissez un numéro, il affiche une animation de labyrinthe puis lance xenia_edge.exe en plein écran (--fullscreen) avec le jeu sélectionné.
	• Il surveille l'appui sur la touche Échap (Esc, code 0x1B) pendant que le jeu tourne : si vous appuyez dessus, le script ferme de force l'émulateur et vous ramène au menu.
