# MANW DRAGON WARRIORS — Unreal Engine 5 rebuild

This is a **new UE5 C++ project foundation** on the `ue5-rebuild` branch. The existing Godot prototype remains untouched on `main`.

## Target
- Primary platform: Android
- Engine baseline: Unreal Engine 5.4
- Visual direction: high-quality 3D anime presentation, cinematic camera, aerial combat, ki/Niagara effects, transformations, and detailed arenas.
- First vertical slice: one playable fighter, one arena, lock-on camera, ground movement, flight, melee combo, and one energy projectile.

## Important asset/licensing rule
The repository does not currently contain production-ready Dragon Ball character meshes, skeletons, facial materials, or animation sets. Do not label primitive placeholders as Goku, Vegeta, or other authentic characters. Add only assets that the project owner has permission to use. Official Dragon Ball models, ripped game assets, logos, and music must not be redistributed without authorization.

## Build requirements
This scaffold is not yet a compiled or installable APK. It requires Unreal Engine 5.4 installed on a desktop, Android SDK/NDK configured through Unreal, and a compatible Android device profile. The current GitHub Actions Godot workflow does not build this UE5 project.

## Next implementation steps
1. Open `ManwDragonWarriors.uproject` in Unreal Engine 5.4 and generate IDE project files.
2. Add the first licensed/authorized rigged fighter asset (skeletal mesh + materials + animations).
3. Implement the fighter controller, lock-on camera, flight, combat state machine, and Niagara effects.
4. Build the first arena with optimized Nanite/Lumen alternatives suitable for Android; mobile rendering must be profiled on the target device.
5. Configure Android packaging and validate a real device build before sharing an APK.

## Current status
Project descriptor, C++ game/editor targets, and base module are scaffolded. No gameplay assets or APK are included yet.
