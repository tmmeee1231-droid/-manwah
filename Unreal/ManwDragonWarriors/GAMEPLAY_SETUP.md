# First gameplay scaffold

This is an early, uncompiled UE 5.4 C++ scaffold. It is not a playable build or APK.

## Added classes

- `AManwFighterCharacter`: third-person camera, ground movement helpers, flight toggle, and projectile spawning.
- `AManwEnergyProjectile`: basic zero-gravity projectile actor with collision and a temporary built-in sphere mesh.

## Blueprint setup after opening in Unreal Editor

1. Generate project files and compile the `ManwDragonWarriorsEditor` target.
2. Create a Blueprint derived from `AManwFighterCharacter`.
3. Assign a permitted skeletal mesh and animation blueprint to the character Blueprint.
4. Create a projectile Blueprint derived from `AManwEnergyProjectile`, then assign it to `EnergyProjectileClass` on the fighter Blueprint.
5. Bind Enhanced Input actions (or equivalent input events) to:
   - Move: call `MoveForward` and `MoveRight`.
   - Camera: call `TurnCamera` and `LookCamera`.
   - Flight: call `ToggleFlight`.
   - Energy attack: call `FireEnergyProjectile`.
6. Set the fighter Blueprint as the default pawn in a GameMode and create a test level.

## Important limitations

- No character mesh, skeleton, facial materials, animation set, aura, beam effects, arena, enemy AI, lock-on system, damage model, or mobile HUD is included yet.
- The projectile uses a basic engine sphere placeholder. Replace it with a licensed visual effect or Niagara system.
- Flight and projectile code are prototype mechanics and need in-editor testing and tuning.
- This branch has not been compiled, packaged, or tested on Android.
- Do not add ripped commercial game assets. Use original or properly licensed assets.
