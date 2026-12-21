'use strict';
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const html = fs.readFileSync(require('node:path').join(__dirname, '..', 'index.html'), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];
const gradient = { addColorStop() {} };
const ctx = new Proxy({
  createLinearGradient: () => gradient,
  createRadialGradient: () => gradient,
  setTransform() {},
  save() {}, restore() {}, beginPath() {}, closePath() {}, moveTo() {}, lineTo() {},
  quadraticCurveTo() {}, bezierCurveTo() {}, arc() {}, ellipse() {}, rect() {},
  fill() {}, stroke() {}, fillRect() {}, strokeRect() {}, clearRect() {}, drawImage() {},
  fillText() {}, translate() {}, rotate() {}, clip() {},
}, { get(target, key) { return key in target ? target[key] : () => {}; }, set(target, key, value) { target[key] = value; return true; } });
function element() {
  return { style: {}, dataset: {}, value: '', checked: false, disabled: false, innerHTML: '',
    onclick: null, addEventListener() {}, focus() {}, click() { this.onclick?.(); },
    classList: { add() {}, remove() {} }, getBoundingClientRect() { return { left: 0, top: 0, width: 1280, height: 720 }; },
    getContext() { return ctx; } };
}
const elements = new Map([['#game', element()], ['#overlay', element()], ['#panel', element()]]);
const rewardChoices = Array.from({ length: 3 }, element);
const document = {
  hidden: false,
  querySelector(selector) { if (!elements.has(selector)) elements.set(selector, element()); return elements.get(selector); },
  querySelectorAll(selector) { return selector === '.choice[data-i]' ? rewardChoices : []; },
  createElement(tag) { return tag === 'canvas' ? element() : element(); },
  addEventListener() {},
};
const window = { addEventListener() {}, AudioContext: undefined, webkitAudioContext: undefined };
const savedProfiles = [];
const sandbox = {
  document, window, innerWidth: 1280, innerHeight: 800, devicePixelRatio: 1,
  localStorage: { getItem() { return null; }, setItem(key, value) { savedProfiles.push([key, value]); } },
  requestAnimationFrame() {}, console, performance,
};
vm.runInNewContext(script, sandbox, { timeout: 3000 });
const game = window.__emberdeepTest;
assert.ok(game, 'game script boots and publishes QA hooks');
const isoSample = game.worldScreen(522, 318);
const isoRoundTrip = game.screenWorld(isoSample.x, isoSample.y);
assert.ok(Math.abs(isoRoundTrip.x - 522) < 1e-9 && Math.abs(isoRoundTrip.y - 318) < 1e-9, 'isometric pointer projection is reversible');
assert.equal(game.state, 'title', 'title screen boots without a player crash');
game.startGame();
assert.equal(game.state, 'play');
assert.equal(game.player.weapon.name, 'Wayfarer Longsword');

// A paused game does not consume its in-game wave timer.
game.setSpawnDelay(1);
game.state = 'paused';
const pausedClock = game.worldTime;
game.update(.5);
assert.equal(game.spawnDelay, 1);
assert.equal(game.worldTime, pausedClock);
game.state = 'play';
game.update(.25);
assert.equal(game.spawnDelay, .75);

// Aim follows a stationary pointer as the player moves.
game.setPointer(700, 300);
game.movePlayer(.016);
const oldAim = game.player.aim;
game.player.x += 60;
game.movePlayer(.016);
assert.notEqual(game.player.aim, oldAim);

// Combo chains expire and dodge i-frames end after roughly 60% of the roll.
assert.equal(game.comboStep(2, .7), 3);
assert.equal(game.comboStep(2, 0), 1);
assert.equal(game.dodgeWindow(.29, .48), true);
assert.equal(game.dodgeWindow(.30, .48), false);

// Telegraph reach and real hit radius share the same source value.
for (const type of ['drowned', 'archer', 'brute', 'cultist', 'bat', 'knight', 'wraith', 'golem', 'mini_knight', 'mini_golem', 'warden']) {
  const profile = game.attackProfile(type);
  assert.equal(profile.hitRadius, profile.reach, `${type} warning and hit radius match`);
}
assert.equal(game.attackProfile('archer').laneLength, 250);
assert.ok(game.bossDurationEstimate() >= 90 && game.bossDurationEstimate() <= 150,
  'Warden health estimates a 90–150 second skilled fight at the tuning DPS');

// Healers must be in range of, and have a clear line to, the ally being healed.
const healer = game.spawnEnemy('cultist', 200, 200);
const ally = game.spawnEnemy('golem', 420, 200);
assert.equal(game.canHealerReach(healer, ally), true);
ally.x = 500;
assert.equal(game.canHealerReach(healer, ally), false);
ally.x = 420;
game.setObstacles([{ x: 310, y: 200, w: 36, h: 90 }]);
assert.equal(game.canHealerReach(healer, ally), false);
game.setObstacles([]);

// Required mini-bosses and the separate final arena actually spawn.
game.setLevel(2); game.setupLevel();
assert.ok(game.enemies.some(e => e.type === 'mini_knight'));
game.setLevel(4); game.setupLevel();
assert.ok(game.enemies.some(e => e.type === 'mini_golem'));
game.setLevel(6); game.setupLevel();
assert.deepEqual(Array.from(game.enemies, e => e.type), ['warden']);


// Run the real floor-gate and reward UI transitions through all six floors.
game.startGame();
for (let floor = 0; floor < 6; floor++) {
  assert.equal(game.level, floor);
  assert.equal(game.state, 'play');
  assert.doesNotThrow(() => game.render(), `floor ${floor + 1} scene renders`);
  for (const enemy of [...game.enemies]) game.killEnemy(enemy);
  if (floor === 0) assert.ok(game.deathAnimations.length > 0, 'creatures visibly enter their death animation');
  if (floor === 1) {
    for (const brazier of game.braziers) {
      game.player.x = brazier.x; game.player.y = brazier.y;
      game.useInteractionAtExit();
    }
    assert.ok(game.exit.open, 'the three braziers open floor two');
  }
  if (floor === 3) {
    game.update(36);
    assert.ok(game.exit.open, 'the foundry opens after its survival timer');
  }
  game.player.x = game.exit.x; game.player.y = game.exit.y;
  game.useInteractionAtExit();
  assert.equal(game.state, 'reward', `floor ${floor + 1} shows a reward`);
  rewardChoices[0].onclick();
  document.querySelector('#next').onclick();
}
assert.equal(game.level, 6);
assert.equal(game.enemies.length, 1);
assert.equal(game.enemies[0].type, 'warden');

// Cinder art and the final boss draw in Canvas without undefined references.
game.player.avatar = 'sentinel';
game.spawnEnemy('cinder', 780, 300);
assert.doesNotThrow(() => game.render());

// Warden defeat starts the escape; the visible path leads to victory.
const warden = game.enemies.find(e => e.type === 'warden');
game.killEnemy(warden);
assert.equal(game.state, 'bossEnding');
game.update(2.5);
assert.equal(game.state, 'outdoor');
assert.equal(game.player.x, 640);
game.player.x = 640;
game.player.y = 610;
game.update(.016);
assert.equal(game.state, 'victory');
assert.equal(game.player.weapon.name, 'Wardenbreaker');
assert.doesNotThrow(() => game.render(), 'outdoor victory art renders');

// Defeat persists the furthest floor as well as the best time.
game.state = 'dying'; game.player.dead = .01; game.update(.02);
assert.equal(game.state, 'dead');
assert.equal(savedProfiles.at(-1)[0], 'emberdeep-profile');
assert.equal(JSON.parse(savedProfiles.at(-1)[1]).floor, 7);

console.log('Emberdeep logic tests passed (pause, aim, combo, healer, attacks, dodge, boss, six-floor progression, rendering, escape, defeat save).');
