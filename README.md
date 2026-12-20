# Dungeons Game — Stage 1

A Godot 4 prototype for the first requested stage: isometric follow camera, mouse aiming, movement, dodge i-frames, melee combo, ranged bolt, three cooldown artifacts, health/potions, hit flash, hitstop, and training dummies.

## Run

1. Install Godot 4.x.
2. Import this folder by opening `project.godot` in Godot.
3. Press **F6** or **F5** to run the training arena.

## Controls

| Input | Action |
| --- | --- |
| WASD / arrows | Move |
| Mouse | Aim |
| Left click | 3-hit melee combo; third hit knocks targets back and triggers hitstop |
| Right click | Ranged bolt (14 unit targeting range, short cooldown) |
| Space | Dodge roll with 0.42 seconds of invulnerability |
| Q | Drink one of three healing potions |
| 1 | Shockwave, damages and knocks back nearby dummies |
| 2 | Healing pulse, restores 35 health |
| 3 | Arcane burst, damages nearby dummies |

## Stage 1 test route

1. Move around the arena and verify the camera follows smoothly while the avatar turns toward the mouse.
2. Left-click a nearby dummy repeatedly. The combo counter cycles through three attacks; the finisher pushes targets and briefly slows time.
3. Right-click while facing a dummy inside the arena. The blue bolt should travel to the target and its health should update in the feedback line.
4. Press Space while testing the dummy area. The player gets a short dodge window; the current training dummies do not attack yet, so the i-frame state is shown as feedback.
5. Press 1, 2, and 3 and confirm their ring effects, target damage/heal, and cooldown labels.
6. Press Q after taking damage in a future combat stage; potions are wired now, and healing can be checked by calling the player damage action in the debugger.

## Scope

The repository was empty, so this starts with Godot 4 and procedural placeholder geometry. Enemy attacks, dungeon generation, gear, camp, save/load, and production audio/art are later stages. Dummies reset their health at zero so the combat loop remains testable.
