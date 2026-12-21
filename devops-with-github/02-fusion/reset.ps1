<#
.SYNOPSIS
  Checks (and optionally restores) the slide 45 Fusion starter so it can be run again.

.DESCRIPTION
  Without -Restore, the script changes no source files. It reinstalls dependencies with npm ci, runs lint,
  tests and build, and confirms the dashboard has no theme implementation yet (User Story #40
  is the live task). With -Restore it first discards local changes under this folder only.
  That needs the starter to be committed; uncommitted starter files are never deleted.
  Browser site data (the saved theme choice) is not touched: clear it in the browser, or use
  a fresh profile.
#>
[CmdletBinding()]
param([switch]$Restore)

$ErrorActionPreference = 'Stop'
$demo = $PSScriptRoot
$repo = (git -C $demo rev-parse --show-toplevel).Trim()
$rel = (Resolve-Path -Relative -RelativeBasePath $repo $demo) -replace '^[.\\/]+', '' -replace '\\', '/'

if ($Restore) {
  git -C $repo cat-file -e "HEAD:$rel/package.json" 2>$null
  if ($LASTEXITCODE -ne 0) {
    throw "The starter isn't committed at HEAD, so there is nothing to restore from. Skipping restore so no files are lost."
  }
  git -C $repo restore --source=HEAD --staged --worktree -- $rel
  git -C $repo clean -fd -- $rel
  Write-Host "Restored $rel from HEAD."
}

Push-Location $demo
try {
  foreach ($step in @('ci --no-audit --no-fund', 'run lint', 'test', 'run build')) {
    Write-Host "`n> npm $step"
    & npm.cmd @($step -split ' ')
    if ($LASTEXITCODE -ne 0) { throw "npm $step failed." }
  }
  $themed = Get-ChildItem src -Recurse -File | Select-String -Pattern 'prefers-color-scheme|data-theme|localStorage' -List
  if ($themed) {
    throw "Theme work is already present ($($themed.Path -join ', ')). Re-run with -Restore, or start the session from a clean base branch."
  }
  Write-Host "`nStarter is clean: light-only dashboard, lint/tests/build pass."
} finally {
  Pop-Location
}
