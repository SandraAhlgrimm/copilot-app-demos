<#
.SYNOPSIS
  Checks (and optionally restores) the slide 38 demo starter so it can be run again.

.DESCRIPTION
  Without -Restore the script is read-only. It:
    * lists leftover Copilot app worktrees, so you can archive those sessions in the app,
    * runs the shelter-api tests,
    * confirms the seeded starting state: TS-12 bug present, no species filter, no FAQ.
  With -Restore it first discards local changes under this folder only
  (git restore + git clean scoped to devops-with-github/01-copilot-app). This needs the
  starter to be committed; uncommitted starter files are never deleted.
#>
[CmdletBinding()]
param([switch]$Restore)

$ErrorActionPreference = 'Stop'
$demo = $PSScriptRoot
$api = Join-Path $demo 'shelter-api'
$repo = (git -C $demo rev-parse --show-toplevel).Trim()
$rel = (Resolve-Path -Relative -RelativeBasePath $repo $demo) -replace '^[.\\/]+', '' -replace '\\', '/'

if ($Restore) {
  git -C $repo cat-file -e "HEAD:$rel/shelter-api/package.json" 2>$null
  if ($LASTEXITCODE -ne 0) {
    throw "The starter isn't committed at HEAD, so there is nothing to restore from. Skipping restore so no files are lost."
  }
  git -C $repo restore --source=HEAD --staged --worktree -- $rel
  git -C $repo clean -fd -- $rel
  Write-Host "Restored $rel from HEAD."
}

Write-Host "`nWorktrees for this repository (archive leftover demo sessions in the app to remove theirs):"
git -C $repo --no-pager worktree list

Write-Host "`nRunning shelter-api tests..."
Push-Location $api
try {
  node --test
  if ($LASTEXITCODE -ne 0) { throw 'Baseline tests failed.' }
  $check = @'
import { adoptionFee } from './src/fees.js';
import { createApp } from './src/server.js';
import { existsSync } from 'node:fs';
const problems = [];
if (adoptionFee({ species: 'cat', born: '2018-12-30' }, '2026-12-21') !== 45) problems.push('TS-12 bug is already fixed');
if (existsSync('docs/adopter-faq.md')) problems.push('docs/adopter-faq.md already exists');
const server = createApp();
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const res = await fetch(`http://127.0.0.1:${server.address().port}/pets?species=iguana`);
server.close();
if (res.status !== 200) problems.push('species filter already implemented');
if (problems.length) { console.error('Not a clean starter: ' + problems.join('; ')); process.exit(1); }
console.log('Starter is clean: TS-12 bug present, no species filter, no FAQ.');
'@
  $check | node --input-type=module -
  if ($LASTEXITCODE -ne 0) { throw 'Starter is not in its clean demo state. Re-run with -Restore, or start sessions from a clean base branch.' }
} finally {
  Pop-Location
}
