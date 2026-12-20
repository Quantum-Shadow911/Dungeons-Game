# Dungeons: First Descent

The supported playable version is a standalone browser game in `index.html`. It needs no engine or libraries. The older Godot files are retained as an experimental prototype and are not required to play or publish the browser game.

## Play locally

Open `index.html` in Chrome. Click the game or press Enter to start. If your browser blocks local file behavior, use GitHub Pages after publishing as below.

## Publish with GitHub Pages

1. Put `index.html` in the root of the `Dungeons-Game` repository.
2. Commit and push it with GitHub Desktop.
3. In GitHub, open **Settings → Pages**. Choose **Deploy from a branch**, select `main` and `/(root)`, then save.
4. Wait for the Pages deployment to finish. The game URL is `https://quantum-shadow911.github.io/Dungeons-Game/`.

## Controls

- **WASD / arrow keys:** move. Movement is normalized; the arena has bounds.
- **Mouse:** aim. **Left click:** melee combo. **Right click:** arc bolt.
- **Space:** dodge in the current movement direction; with no movement input it dodges toward the aim direction. Direction is locked for the roll.
- **Q:** drink a potion when hurt. **1:** shockwave. **2:** healing pulse. **3:** arcane burst.
- **Enter:** start or restart. Clicking the canvas also starts/restarts.

## Play loop and current limits

Start in the arena, learn controls from the HUD, and defeat the red raider. It approaches, shows a red danger circle before striking, then recovers. Dodge during the warning. Defeating it clears the room; being hit down to zero health ends the run. Restart with Enter or a click. Training dummies are optional targets for practicing attacks. Controller, touch, audio, inventory, procedural levels, and save/load are not implemented.

## Repeatable checks

1. Move diagonally and verify speed stays consistent and the player remains inside the room.
2. Move while aiming at the raider, attack, and confirm the visible facing marker and attack follow the mouse.
3. Start a dodge, move the mouse during it, and confirm the roll direction stays fixed; dodge through the raider's red windup to check invulnerability.
4. Let the raider hit you to check health loss; use a potion while hurt, then try at full health and confirm it is not consumed.
5. Use each numbered ability and confirm its visible effect and cooldown; try again before cooldown ends.
6. Defeat the raider to see the clear screen, then restart. Let it defeat you to see the retry screen.
