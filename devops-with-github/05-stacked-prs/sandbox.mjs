// Publishes the six-layer Ring Toss stack to the private sandbox repo.
//   node sandbox.mjs publish        seed main if the repo has none, then push the six
//                                   layer branches, open their PRs and link the stack
//   node sandbox.mjs reset --yes    close only the six Ring Toss PRs, delete only their
//                                   branches, then publish them again on the current main
// main is never force-pushed or modified once it exists. Nothing is ever merged.
import { spawnSync } from 'node:child_process';
import { cpSync, mkdirSync, rmSync } from 'node:fs';
import { basename, join } from 'node:path';

const repo = 'SandraAhlgrimm/devops-with-github-sandbox';
const trunk = 'main';
const root = import.meta.dirname;
const work = join(root, '.sandbox', 'clone');
const layers = [
  ['01-db-schema', 'db-schema', 'Add database schema and migrations',
    'Adds a versioned SQLite migration for ordered throws (`db.py`, `migrations/001_create_throws.sql`). The starter still runs unchanged.'],
  ['02-game-models', 'game-models', 'Define backend data models',
    'Adds Blue/Orange players, miss/outer/center targets and parameterized reads and writes (`models.py`). No HTTP changes.'],
  ['03-api-endpoints', 'api-endpoints', 'Implement REST API endpoints',
    'Adds `GET /api/game` and `POST /api/throws`: validates requests (400), persists throws and returns ordered history. No scoring yet.'],
  ['04-scoring-engine', 'scoring-engine', 'Add scoring engine with streak bonuses',
    'Miss 0, outer 2, center 5; +2 per center from a player\'s second consecutive center; first to 21 wins. The API returns scores and winner and rejects throws after a win (409).'],
  ['05-frontend-ui', 'frontend-ui', 'Add React frontend game components',
    'React + Vite scoreboard in `frontend/`: player selector, three throw buttons, live scores and a winner banner. `/api` is proxied to the server.'],
  ['06-tests-and-docs', 'tests-and-docs', 'Add test suites and documentation',
    'pytest suites for scoring/streaks, winner detection and migrations, plus API integration tests (validation, persistence, concurrent finishing throws). `RING_TOSS.md` documents how to run the game and the rules.'],
];
const branches = layers.map(([, suffix]) => `ringtoss/${suffix}`);
const trailer = 'Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>';

function run(command, args, { cwd = work, capture = false, allowFail = false } = {}) {
  const result = spawnSync(command, args, { cwd, encoding: 'utf8', stdio: capture ? ['ignore', 'pipe', 'pipe'] : 'inherit' });
  if (result.error) throw result.error;
  if (result.status !== 0 && !allowFail) {
    throw new Error(`${command} ${args.join(' ')} failed (${result.status})${capture ? `\n${result.stderr}` : ''}`);
  }
  return capture ? result.stdout.trim() : result.status;
}
const git = (...args) => run('git', ['-c', 'core.autocrlf=false', '-c', 'commit.gpgSign=false', ...args]);
const gitOut = (...args) => run('git', args, { capture: true });
const gh = (...args) => run('gh', args, { capture: true });
const ghJson = (...args) => JSON.parse(gh(...args) || 'null');

function copy(source) {
  cpSync(source, work, {
    recursive: true,
    filter: (path) => !['.git', 'node_modules', 'dist', '__pycache__', '.pytest_cache'].includes(basename(path)),
  });
}

function freshClone() {
  rmSync(join(root, '.sandbox'), { recursive: true, force: true });
  mkdirSync(work, { recursive: true });
  git('init', '--quiet', `--initial-branch=${trunk}`);
  git('remote', 'add', 'origin', `https://github.com/${repo}.git`);
  if (!run('git', ['ls-remote', '--heads', 'origin', `refs/heads/${trunk}`], { capture: true })) return false;
  git('fetch', '--quiet', 'origin', trunk);
  return true;
}

function commit(message) {
  git('add', '--all', '--', '.');
  git('commit', '--quiet', '-m', message, '-m', trailer);
}

function openRingTossPrs() {
  const prs = ghJson('pr', 'list', '--repo', repo, '--state', 'open', '--limit', '200',
    '--json', 'number,headRefName,isCrossRepository,url');
  return prs.filter((pr) => !pr.isCrossRepository && branches.includes(pr.headRefName));
}

function publish() {
  const hasTrunk = freshClone();
  if (hasTrunk) {
    git('switch', '--quiet', '-c', trunk, `origin/${trunk}`);
    console.log(`Using existing ${trunk} (not modified).`);
  } else {
    copy(join(root, 'starter'));
    commit('Seed the Ring Toss starter');
    git('push', '--quiet', 'origin', trunk);
    console.log(`Seeded ${trunk} with the Ring Toss starter.`);
  }
  const existing = run('git', ['ls-remote', '--heads', 'origin', ...branches.map((b) => `refs/heads/${b}`)], { capture: true });
  if (existing) throw new Error(`Ring Toss branches already exist on ${repo}. Run node sandbox.mjs reset --yes.`);

  for (const [directory, suffix, title] of layers) {
    git('switch', '--quiet', '-c', `ringtoss/${suffix}`);
    copy(join(root, 'layers', directory));
    commit(title);
  }
  git('push', '--quiet', '--atomic', 'origin', ...branches.map((b) => `${b}:refs/heads/${b}`));

  const urls = [];
  layers.forEach(([, suffix, title, body], index) => {
    const base = index === 0 ? trunk : branches[index - 1];
    urls.push(gh('pr', 'create', '--repo', repo, '--head', `ringtoss/${suffix}`, '--base', base,
      '--title', title, '--body', `Layer ${index + 1} of 6 in the Ring Toss stack.\n\n${body}`));
  });
  run('gh', ['stack', 'link', '--base', trunk, ...urls]);

  const top = ghJson('api', `repos/${repo}/pulls/${urls.at(-1).split('/').pop()}`);
  console.log(`\nRepo: https://github.com/${repo}`);
  urls.forEach((url, i) => console.log(`Layer ${i + 1}: ${url}`));
  console.log(`Stack: ${JSON.stringify(top.stack ?? 'not reported by the API')}`);
}

function reset() {
  freshClone();
  const prs = openRingTossPrs();
  const stacks = new Set();
  for (const pr of prs) {
    const stack = ghJson('api', `repos/${repo}/pulls/${pr.number}`).stack;
    if (stack?.number) stacks.add(stack.number);
  }
  for (const number of stacks) {
    // Only dissolve a stack whose members are all Ring Toss PRs.
    const members = ghJson('api', `repos/${repo}/pulls?state=all&per_page=100`)
      .filter((pr) => pr.stack?.number === number);
    if (members.some((pr) => !branches.includes(pr.head.ref) || pr.head.repo?.full_name !== repo)) {
      throw new Error(`Stack ${number} contains PRs outside the Ring Toss layers; not touching it.`);
    }
    run('gh', ['stack', 'unstack', String(number)]);
  }
  for (const pr of [...prs].sort((a, b) => b.number - a.number)) {
    gh('pr', 'close', String(pr.number), '--repo', repo, '--comment', 'Closed by sandbox.mjs reset; the stack is recreated.');
    console.log(`Closed ${pr.url}`);
  }
  const remote = run('git', ['ls-remote', '--heads', 'origin', ...branches.map((b) => `refs/heads/${b}`)], { capture: true })
    .split('\n').filter(Boolean).map((line) => line.split('refs/heads/')[1]);
  if (remote.length) git('push', '--quiet', 'origin', ...remote.map((b) => `:refs/heads/${b}`));
  publish();
}

const args = process.argv.slice(2);
if (args.length === 1 && args[0] === 'publish') publish();
else if (args.length === 2 && args[0] === 'reset' && args[1] === '--yes') reset();
else throw new Error('Usage: node sandbox.mjs publish | node sandbox.mjs reset --yes');
