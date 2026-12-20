# Emberdeep: The Sunken Citadel

A standalone, original browser dungeon crawler inspired by isometric action adventures. It uses only HTML, CSS, Canvas, and built-in Web Audio: no game engine, downloads, or external assets are required. A separate Godot experiment exists in the parent project folder but is not required; the supported game is `index.html`.

## Play

Open `index.html` in Chrome and click **Begin the descent**. Music begins after that first click. The run has three floors with two encounters each. Clear both encounters, choose a boon, and descend through the portal. Defeat the Ash Warden on floor three to win.

## Controls

- **WASD / arrow keys:** move. Diagonal movement is normalized and movement stays within the room.
- **Mouse:** aim; **left click:** three-step blade combo; **right click** or **F:** fire an aimed bolt.
- **Space:** dodge in the direction held when you press it; with no movement input, dodge toward your aim. Direction stays locked during the roll.
- **Q:** use a healing potion when injured. **1:** Frost Ring; **2:** Heart Pulse; **3:** Chain Arc.
- **E:** descend when the room is clear. **Esc:** pause/resume. **M:** toggle the original synthesized score.

## What is in the run

The run contains a melee raider, a ranged archer with a visible targeting lane, a heavy bruiser with a slower area warning, a healer that restores allies, and the Ash Warden boss. Foes drop gold and occasional relic shards. Floor rewards let you choose weapon damage, armor/health, or bow power. There are hit flashes, impact sparks, knockback, dodge invulnerability, health/potion HUD, ability cooldowns, a pause flow, a win/defeat screen, and a local best-floor record.

Music and sound are generated in the browser from original oscillator tones. Audio starts after the player clicks the start button and can be muted with M. All attacks have visual warnings, so sound is optional.

## Share online

To publish through GitHub Pages, place `index.html` at the root of the repository, commit and push it, then open **Settings → Pages** and choose **Deploy from a branch → main → /(root)**. The browser link will be `https://quantum-shadow911.github.io/Dungeons-Game/` after Pages reports deployment complete.

## Manual test route

1. Move in a diagonal and aim at a different enemy; the blade and bow should follow the pointer.
2. When the raider or bruiser shows its red warning area, dodge through the attack. Check that the same roll direction holds if the mouse moves.
3. Watch the archer’s blue lane and sidestep it; let an enemy hit you, then use Q while hurt. At full health, the potion should remain unused.
4. Use each numbered relic and observe its effect and cooldown. The heart pulse should not spend cooldown at full health.
5. Find the healer and interrupt it; defeat the room, choose a boon, then press E at the portal.
6. Reach floor three, defeat the Ash Warden, and verify the clear screen. Esc pauses and resumes; M toggles music.

## Current limits

This is a focused, single-player browser game with three hand-built encounter sets, not a procedural campaign. Controller, touch controls, online save sync, inventory screens, and voice/audio recordings are out of scope. The best-floor marker is stored locally in the current browser.
