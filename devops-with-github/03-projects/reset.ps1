<#
.SYNOPSIS
  Checks (and optionally restores) the slide 56 Projects starter so it can be run again.

.DESCRIPTION
  Without -Restore the script is read-only. It runs the CLI and tests and confirms the
  "Activity date filter" child task hasn't been implemented yet. With -Restore it first
  discards local changes under this folder only. That needs the starter to be committed;
  uncommitted starter files are never deleted. Projects, child sessions and any cloud
  sessions are managed in the app: archive them there.
#>
[CmdletBinding()]
param([switch]$Restore)

$ErrorActionPreference = 'Stop'
$demo = $PSScriptRoot
$repo = (git -C $demo rev-parse --show-toplevel).Trim()
$rel = (Resolve-Path -Relative -RelativeBasePath $repo $demo) -replace '^[.\\/]+', '' -replace '\\', '/'

if ($Restore) {
  git -C $repo cat-file -e "HEAD:$rel/activity.mjs" 2>$null
  if ($LASTEXITCODE -ne 0) {
    throw "The starter isn't committed at HEAD, so there is nothing to restore from. Skipping restore so no files are lost."
  }
  git -C $repo restore --source=HEAD --staged --worktree -- $rel
  git -C $repo clean -fd -- $rel
  Write-Host "Restored $rel from HEAD."
}

Push-Location $demo
try {
  $summary = node activity.mjs
  if ($summary -ne 'Checkout activity: 5 events (3 successful, 2 failed)') { throw "Unexpected summary: $summary" }
  node --test
  if ($LASTEXITCODE -ne 0) { throw 'Baseline tests failed.' }
  if (Select-String -Path activity.mjs -Pattern '--since' -SimpleMatch -Quiet) {
    throw 'The --since filter is already implemented. Re-run with -Restore, or start the child from a clean base branch.'
  }
  Write-Host "`nStarter is clean: 5 events, no --since filter."
} finally {
  Pop-Location
}
