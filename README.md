# Emberdeep: The Sunken Citadel

Emberdeep is a self-contained browser action adventure made with HTML, Canvas, and Web Audio. The game has no engine, downloads, or build step. Its art and music are generated in the page.

## Play it

Open `index.html` in Chrome and select **Enter the manor**. Music starts after that click so the browser can enable sound.

The campaign has six progressively harder dungeon floors, then a separate Ash Warden boss arena. After the Warden falls, the game switches to a playable sunrise meadow and victory scene.

## Controls

- **WASD / arrow keys:** move
- **Mouse:** aim
- **Left click:** blade combo
- **Right click / F:** bow
- **Space:** dodge in the direction held; with no movement input, dodge toward aim
- **Q:** potion
- **1 / 2 / 3:** Frost Ring, Heart Pulse, and Chain Arc
- **E:** interact with braziers or an open floor gate
- **Esc:** pause or resume
- **M:** mute or unmute music

Touch buttons appear in a separate control strip below the playfield on narrow screens. The title screen lets you choose an avatar look, difficulty, longer warning assistance, and audio/visual settings.

## What is in the game

- **Six floors:** Flooded Gatehouse, Sunken Barracks, Drowned Archives, Ember Foundry, Obsidian Crypt, and Warden’s Keep. Each has its own palette, encounter, objective, and music.
- **Final boss arena:** the Ash Warden has three phases, poise, a slam shockwave, an ember fan, a charge, cinder-thralls, and temporary fire patches. Its warnings match the attack hit areas.
- **Enemy roles:** drowned raider, skeletal archer, brute, cultist healer, cave bat, armored knight, ember wraith, stone golem, and cinder-thrall. Floors three and five have mini-bosses.
- **Combat feedback:** attack commitment, hitstop, knockback, hit numbers, damage flashes, dodge i-frames, a short recovery, and a rewarded perfect dodge.
- **Loot and progression:** start with the Wayfarer Longsword, collect stronger drops, level up, choose boons between floors, and spend gold on potions, weapon upgrades, or armor.
- **Game feel:** a skewed isometric room view with upright projected characters, bevel-shaded masonry, floor-specific stone details and lighting, pathfinding around props, enemy/player separation, a scrolling objective and minimap, selectable avatar looks, a moving cloth cape, animated attack/death poses, hit reactions, and persistent local records.
- **Audio:** original generated music for each floor, a boss theme, and an upbeat major-key escape theme. Synthesized effects include steel, stone, bow, water, footsteps, healing, and bells. Master, music, and effects volumes are separate.
- **Ending:** the boss music crossfades when the Warden falls. The hero walks down the meadow path; villagers, birds, sunrise light, drifting pollen, fireworks, and the escape chest appear outside.

## Run the checks

With Node.js installed, run:

```sh
node tests/check.cjs
```

This extracts the page’s inline script into a temporary file for `node --check`, then runs headless logic checks for pause timers, pointer aim, combo expiration, healer range and line of sight, attack radii, dodge timing, mini-boss spawns, cinder rendering, the boss duration estimate, and the full six-floor gate/reward progression, ending transition, victory rendering, and defeat record saving.

## GitHub Pages

To publish the game, place `index.html` at the repository root and enable **Settings → Pages → Deploy from a branch → main → /(root)**. Once the Pages build is green, open:

<https://quantum-shadow911.github.io/Dungeons-Game/>

GitHub Pages updates only after the new files are pushed to the repository. Opening a local `index.html` works without that step.

## Limits

This is a stylized 2D Canvas game, not a 3D or photorealistic game. Its creatures, hero, rooms, lighting, particles, and music are procedural original creations, so the visuals cannot match a large commercial game’s detailed 3D models and animations. The headless Node checks pass for syntax, combat rules, six-floor progression, rendering calls, and the ending. I could not hand-play the campaign in Chrome during this session because computer-browser access was blocked; automated checks do not replace a full playthrough. Saved records stay in the current browser’s local storage.

The unused Godot prototype is kept separately in `godot-prototype/` and is not needed to play the browser version.
