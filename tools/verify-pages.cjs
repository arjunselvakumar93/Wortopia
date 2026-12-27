const assert = require('node:assert/strict');
const fs = require('node:fs');
const {createHash} = require('node:crypto');
const {execFileSync} = require('node:child_process');
const hashes = require('./pages-package.json');

const root = process.argv[2] || 'docs';
const read = name => fs.readFileSync(root + '/' + name);
const files = fs.readdirSync(root).filter(name =>
  name.startsWith('index.') || name === 'build.json' || name === '.nojekyll');
assert.deepEqual(files.sort(), Object.keys(hashes).sort());
for (const name of files) {
  assert.equal(createHash('sha256').update(read(name)).digest('hex'), hashes[name], name);
}
const manifest = JSON.parse(read('build.json'));
assert.equal(manifest.version, process.env.WORTOPIA_RELEASE || '0.6.1');
assert.match(manifest.commit, /^[a-f0-9]{40}$/);
assert.match(manifest.run, /^\d+$/);
const html = read('index.html').toString();
assert.ok(html.includes(`<meta name="wortopia-build" content="${manifest.version}">`));
const config = JSON.parse(html.match(/const config = (.*);/)[1]);
assert.equal(config.executable, 'index');
for (const name of ['index.pck', 'index.wasm']) {
  assert.equal(config.fileSizes[name], fs.statSync(root + '/' + name).size, name);
}
// A release commit contains an earlier source commit's export. Never compare
// the package commit's own SHA with a value inside that package.
execFileSync('git', ['merge-base', '--is-ancestor', manifest.commit, 'HEAD']);
execFileSync('git', ['diff', '--exit-code', manifest.commit, 'HEAD', '--', 'godot_project']);
for (const file of ['ASSET_LICENSES.md', 'learning/a1/downloads/wortopia-a1-vocabulary.csv',
  'learning/a1/downloads/wortopia-a1-flashcards.tsv']) {
  assert.ok(fs.statSync('docs/' + file).size > 0, file);
}
console.log('Verified', files.length, 'Pages files from', manifest);
