# MANW: DRAGON WARRIORS — Prototype 0.4

A Godot 4 Android-oriented 3D anime-fighting prototype using original procedural placeholder visuals.

## Current prototype features
- 3D arena with atmospheric lighting and arena pillars
- Procedurally assembled humanoid fighter visuals: torso, head, spiked hair, arms, gloves, legs and boots
- Three selectable original fighter styles: MANW WARRIOR, VOLT STRIKER, and SHADOW FIGHTER, with different body colors
- Player movement, vertical flight, boost and basic floating idle motion
- Melee attacks with knockback
- Energy projectile with glow and transformation damage bonus
- Transformation toggle with increased speed, stronger aura and enhanced attacks
- Basic rival AI that approaches, attacks, and fires energy blasts
- Follow camera, mobile touch controls, fighter-selection buttons and live health bars
- Character collision shape and landscape Android viewport configuration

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
- Unique rigged character models, skeletal animations and cinematic moves
- Finished animation sets for running, punching, flying and taking damage
- Team matchmaking, private rooms, and online multiplayer
- Production-quality sound, effects, menus and optimization on real devices

## Next milestones
1. Replace procedural placeholder fighters with original/licensed rigged 3D characters.
2. Add proper skeletal combat and flight animations, special attacks and more arenas.
3. Add online private rooms, parties, matchmaking and an authoritative multiplayer server.
4. Test on Android devices and prepare a verified APK export.

## IP note
This prototype uses generic original placeholder fighter visuals and does not include Dragon Ball character models, names, music, logos, or other franchise assets. Use assets you own or are licensed to distribute.
