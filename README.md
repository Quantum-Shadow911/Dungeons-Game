# Emberdeep: The Sunken Citadel

A standalone, original browser dungeon action game built with HTML, CSS, Canvas, and Web Audio. No game engine, asset downloads, or build step is required. The supported game is `index.html`.

## Play

Open `index.html` in Chrome and click **Begin the descent**. Music begins after the click. Clear the encounters on floors one and two, pick one boon after each floor, and descend. Floor three is the Ash Warden boss fight. After defeating it, collect the legendary Wardenbreaker and reach the glowing manor gate; press E nearby to escape and claim your run reward.

## Controls

- **WASD / arrow keys:** move. Diagonal movement is normalized and the hero stays in the room.
- **Mouse:** aim; **left click:** three-step blade combo; **right click** or **F:** fire an aimed bow bolt.
- **Space:** dodge in the direction held when pressed; with no movement input, dodge toward aim. Direction is locked during the roll. Dodge energy regenerates.
- **Q:** use a healing potion while hurt. **1:** Frost Ring; **2:** Heart Pulse; **3:** Chain Arc.
- **E:** descend or escape when near an open gate. **Esc:** pause/resume. **M:** toggle music.

## Features

- Three distinct floors with different original musical motifs, encounter mixes, lighting, and a dedicated boss score on the final floor.
- Five enemy roles: melee raider, ranged archer, heavy bruiser, healer, and Ash Warden boss. The archer marks a firing lane; melee enemies show area warnings before striking.
- Weapons begin with the Wayfarer Blade. Enemies can drop stronger weapons; pickups automatically equip a damage upgrade. The boss drops the legendary Wardenbreaker.
- Gold, relic shards, floor reward choices, level-ups, three artifacts, healing potions, hit feedback, pause, escape, win/defeat screens, and local best-run tracking.
- Original synthesized score and sound effects generated with Web Audio. Audio starts after the start-button click and can be muted with M; visual telegraphs keep attacks readable without sound.

## Publish with GitHub Pages

Put `index.html` at the repository root, commit and push, then select **Settings → Pages → Deploy from a branch → main → /(root)**. Wait for the Pages workflow to show a green check before opening `https://quantum-shadow911.github.io/Dungeons-Game/`.

## Repeatable checks

1. Load the page and confirm the title screen appears. Click Begin; verify floor one starts and music plays.
2. Aim while moving, use the blade combo and bow, and confirm hit reactions. Kill foes and pick up a better weapon.
3. Dodge through the melee warning and sideways from the archer lane. Let an enemy hit you, then use Q. At full health, a potion must not be spent.
4. Use all three numbered relics, then use each floor’s reward screen to choose a boon.
5. Reach floor three. Defeat the Ash Warden, collect the legendary weapon, walk to the glowing gate, and press E to escape.
6. Check Esc pause/resume, M mute/unmute, and retry after both victory and defeat.

## Limits

This is a fixed three-floor browser campaign, not a procedural or 3D game. Controller and touch controls, online save sync, inventory screens, and recorded audio are not implemented. Best-run progress is stored locally in the browser when storage is available. A separate Godot experiment exists in the parent project folder but is not needed for this game.
