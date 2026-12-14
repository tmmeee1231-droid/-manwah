# MANW: DRAGON WARRIORS — Prototype 0.3

A Godot 4 Android-oriented 3D anime-fighting prototype.

## Current prototype features
- 3D arena with atmospheric lighting and arena pillars
- Player movement, vertical flight, and boost
- Melee attack and energy projectile
- Basic rival AI that approaches, attacks, and fires energy blasts
- Follow camera
- Mobile touch movement and combat buttons
- Three selectable original fighter styles: MANW WARRIOR, VOLT STRIKER, and SHADOW FIGHTER
- On-screen mobile fighter-selection buttons and keyboard shortcuts 1–3
- Transformation toggle from the mobile HUD or T key, with a speed boost and aura/color change
- Player/rival color distinction and live health bars
- Character collision shape and hitbox resources
- Landscape Android viewport and canvas scaling configuration

## Controls (keyboard testing)
- WASD: move
- Space / C: fly up / down
- Shift: boost
- J: melee
- K: energy blast
- 1 / 2 / 3: select fighter style
- T: transform / return to normal

## Run
1. Install Godot 4.3 or newer.
2. Import `project.godot` in Godot Project Manager.
3. Press F6/F5 to run.

## Android export
Install Godot Android export templates and configure Android SDK/JDK in Editor Settings. Add an Android export preset and export an APK. This repository currently contains source code, not a verified prebuilt APK.

## Not implemented yet
- Full character roster with unique rigged 3D models and animations
- Cinematic special moves and polished visual effects
- Team matchmaking, private rooms, and online multiplayer
- Production-quality sound, effects, and menus

## Next milestones
1. Add original/licensed character models, animations and a dedicated selection screen.
2. Improve touch joystick and action-button layout for Android.
3. Add more transformations, arenas, animation and VFX.
4. Add online private rooms, parties, matchmaking and an authoritative multiplayer server.

## IP note
This starter uses generic placeholder fighters and original style labels. It does not include Dragon Ball character models, names, music, logos, or other franchise assets. Use assets you own or are licensed to distribute.
