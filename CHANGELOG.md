# Changelog

## 2026-12-20

- Rebuilt campaign progression as six distinct dungeon floors followed by a separate Ash Warden arena.
- Restored the floor three Archive Captain and floor five Crypt Keeper mini-bosses.
- Fixed the missing escape transition and the cinder-thrall canvas reference error.
- Matched melee arcs, ranged travel distance, fan spread, and the Warden shockwave to their warnings.
- Scaled incoming damage by enemy type, added player hurt invulnerability, knockback, damage numbers, and corrected dodge timing/reward behavior.
- Fixed pause-safe game timers, pointer aim updates, combo expiration, healer ally range/line of sight, and defeat record saving.
- Added a selectable avatar appearance, moving cloth cape, enemy silhouettes, floor six keep theme, and unique boss/escape tracks.
- Added the playable sunrise escape, villagers, birds, light rays, reward chest, and animated fireworks.
- Added `tests/check.cjs` and `tests/logic.test.cjs` for syntax checks, pause/input/combat bugs, floor transitions, boss ending, and defeat records.
- Moved the Godot prototype into `godot-prototype/`, removed `.DS_Store`, and added `.gitignore`.

## 2026-12-20 · Isometric art pass

- Replaced the flat overhead presentation with an isometric room projection and inverse pointer mapping; character sprites and the HUD remain upright.
- Reworked room walls and obstacles with bevel faces, material shading, masonry seams, floor-specific decorations, ambient dust, and color grading.
- Rebuilt the hero and enemy rendering with distinct equipment/silhouettes, breathing, weapon trails, dodge tumble, death poses, ash, and clearer armor details.
- Added low-morale retreat behavior and spatially attenuated movement/ambient effects.
- Moved touch controls below the game canvas so they no longer cover the play area.
- Expanded headless checks to render all campaign floors and verify isometric pointer round-trips.
- Added a regression guard that rejects browser timeouts and intervals in the game script.
