import { spawnSync } from 'node:child_process';
import { cpSync, mkdirSync, writeFileSync } from 'node:fs';
import { basename, join } from 'node:path';

const root = import.meta.dirname;
const rehearsal = join(root, '.rehearsal');
const fixture = join(rehearsal, 'ring-toss');
const layers = [
  ['01-db-schema', 'db-schema', 'Add database schema and migrations'],
  ['02-game-models', 'game-models', 'Define backend data models'],
  ['03-api-endpoints', 'api-endpoints', 'Implement REST API endpoints'],
  ['04-scoring-engine', 'scoring-engine', 'Add scoring engine with streak bonuses'],
  ['05-frontend-ui', 'frontend-ui', 'Add React frontend game components'],
  ['06-tests-and-docs', 'tests-and-docs', 'Add test suites and documentation'],
];
const usage = 'Usage: node setup.mjs [--layer <0-6>] | node setup.mjs --branches';

const args = process.argv.slice(2);
let mode = 'starter';
let upTo = 0;
if (args.length === 1 && args[0] === '--branches') {
  mode = 'branches';
} else if (args.length === 2 && args[0] === '--layer' && /^[0-6]$/.test(args[1])) {
  mode = 'files';
  upTo = Number(args[1]);
} else if (args.length) {
  throw new Error(usage);
}

try {
  mkdirSync(rehearsal);
} catch (error) {
  if (error.code !== 'EEXIST') throw error;
  throw new Error('A rehearsal already exists. Review it before running node reset.mjs --yes.');
}
writeFileSync(join(rehearsal, '.ring-toss-fixture'), 'ring-toss fixture v1\n', { flag: 'wx' });
mkdirSync(fixture);

function copy(source) {
  cpSync(source, fixture, {
    recursive: true,
    filter: (path) => !['.git', 'node_modules', 'dist', '__pycache__', '.pytest_cache'].includes(basename(path)),
  });
}

for (const name of ['GIT_DIR', 'GIT_COMMON_DIR', 'GIT_WORK_TREE', 'GIT_INDEX_FILE', 'GIT_NAMESPACE', 'GIT_CONFIG', 'GIT_CONFIG_PARAMETERS', 'GIT_CONFIG_COUNT', 'GIT_OBJECT_DIRECTORY', 'GIT_ALTERNATE_OBJECT_DIRECTORIES']) {
  delete process.env[name];
}

function git(...args) {
  const result = spawnSync('git', [
    '-c', `core.hooksPath=${join(fixture, '.git', 'disabled-hooks')}`,
    '-c', 'commit.gpgSign=false', '-c', 'core.autocrlf=false',
    '-c', 'user.name=Ring Toss Demo', '-c', 'user.email=ring-toss@example.invalid', ...args,
  ], { cwd: fixture, stdio: 'inherit' });
  if (result.error) throw result.error;
  if (result.status !== 0) throw new Error(`Local fixture git ${args[0]} failed (${result.status})`);
}

function commit(message) {
  git('add', '--all', '--', '.');
  git('commit', '--quiet', '-m', message, '-m', 'Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>');
}

copy(join(root, 'starter'));
if (mode === 'branches') {
  // Commits stay in this throwaway repo under .rehearsal; it has no remotes.
  git('init', '--quiet', '--template=', '--initial-branch=main');
  commit('Seed the Ring Toss starter');
  for (const [directory, suffix, title] of layers) {
    git('switch', '--quiet', '-c', `ringtoss/${suffix}`);
    copy(join(root, 'layers', directory));
    commit(title);
  }
  console.log(`Local six-layer fallback repo (no remotes, top branch checked out): ${fixture}`);
} else {
  for (const [directory] of layers.slice(0, upTo)) copy(join(root, 'layers', directory));
  const state = upTo ? `starter + layers 1-${upTo}` : 'starter';
  console.log(`Local ${state} as plain files (no Git repository): ${fixture}`);
}