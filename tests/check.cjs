'use strict';
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const root = path.join(__dirname, '..');
const html = fs.readFileSync(path.join(root, 'index.html'), 'utf8');
const match = html.match(/<script>([\s\S]*?)<\/script>/);
if (!match) throw new Error('Could not find the self-contained game script.');
if (/\bsetTimeout\s*\(|\bsetInterval\s*\(/.test(match[1])) {
  throw new Error('Game delays and music scheduling must not rely on browser timers.');
}
const file = path.join(os.tmpdir(), `emberdeep-script-${process.pid}.js`);
try {
  fs.writeFileSync(file, match[1]);
  const syntax = spawnSync(process.execPath, ['--check', file], { stdio: 'inherit' });
  if (syntax.status !== 0) process.exit(syntax.status || 1);
} finally {
  try { fs.unlinkSync(file); } catch {}
}
const logic = spawnSync(process.execPath, [path.join(__dirname, 'logic.test.cjs')], { stdio: 'inherit' });
process.exit(logic.status || 0);
