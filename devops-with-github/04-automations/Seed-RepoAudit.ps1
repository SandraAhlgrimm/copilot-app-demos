[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]*/[a-zA-Z0-9_.-]+$')]
    [string]$Repository = 'SandraAhlgrimm/devops-with-github-sandbox',

    [ValidateRange(1, 365)]
    [int]$StaleDays = 45,

    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$Marker = '<!-- repo-audit-demo -->'
$seeds = Join-Path $PSScriptRoot 'repo-audit-seeds'
$coAuthor = 'Co-authored-by: Copilot App <223556219+Copilot@users.noreply.github.com>'

$plan = @(
    [pscustomobject]@{
        Kind = 'ci'; Branch = 'repo-audit-demo/health-endpoint'
        Title = 'Add /health endpoint for uptime checks'
        Body = "Adds a JSON health endpoint for the uptime monitor, plus a smoke test that runs on every pull request.`n`n``curl http://127.0.0.1:4175/health```n`n$Marker"
        Files = @('server.py', 'test_server.py', '.github/workflows/ring-toss-smoke.yml'); Backdate = $false
    },
    [pscustomobject]@{
        Kind = 'review'; Branch = 'repo-audit-demo/lan-play'
        Title = 'Let players on the same network join the game'
        Body = "Binds the server to all interfaces so friends on the same Wi-Fi can play from their phones.`n`n$Marker"
        Files = @('server.py'); Backdate = $false
    },
    [pscustomobject]@{
        Kind = 'stale'; Branch = 'repo-audit-demo/port-troubleshooting'
        Title = 'Document what to do when port 4175 is busy'
        Body = "Adds a troubleshooting section for the most common setup problem.`n`n$Marker"
        Files = @('README.md'); Backdate = $true
    }
)

function Invoke-Native([string]$Exe, [string[]]$Arguments) {
    $output = & $Exe @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Exe $($Arguments[0]) failed ($LASTEXITCODE)." }
    $output
}

$repo = Invoke-Native gh @('api', '--hostname', 'github.com', "repos/$Repository") | ConvertFrom-Json
if ($repo.full_name -ne $Repository -or $repo.visibility -notin @('private', 'internal')) {
    throw 'Seeding is limited to the exact private or internal sandbox named in -Repository.'
}
$base = $repo.default_branch

$remoteBranches = @(Invoke-Native gh @('api', '--hostname', 'github.com', "repos/$Repository/git/matching-refs/heads/repo-audit-demo/") |
    ConvertFrom-Json | ForEach-Object { $_.ref -replace '^refs/heads/', '' })
foreach ($seed in $plan) {
    $exists = $seed.Branch -in $remoteBranches
    $what = if ($exists) { 'skip, branch already exists (run Reset-Demo.ps1 first to reseed)' } else {
        $date = if ($seed.Backdate) { "commit dated $StaleDays days ago, " } else { '' }
        "push $($seed.Branch) from $base ($($date)files: $($seed.Files -join ', ')) and open PR '$($seed.Title)'"
    }
    Write-Output "${Repository} [$($seed.Kind)]: $what"
    $seed | Add-Member Skip $exists
}
$todo = @($plan | Where-Object { -not $_.Skip })
if (-not $Apply) { Write-Output 'Preview only; nothing changed. Add -Apply after checking the plan.'; return }
if (-not $todo) { return }

$work = Join-Path ([IO.Path]::GetTempPath()) "repo-audit-seed-$([guid]::NewGuid().ToString('n'))"
$git = @('-c', 'credential.helper=', '-c', 'credential.helper=!gh auth git-credential', '-c', 'commit.gpgSign=false')
try {
    Invoke-Native git (@($git) + @('clone', '--quiet', '--branch', $base, "https://github.com/$Repository.git", $work)) | Out-Null
    $baseSha = (Invoke-Native git @('-C', $work, 'rev-parse', 'HEAD')).Trim()
    foreach ($seed in $todo) {
        if (-not $PSCmdlet.ShouldProcess("$Repository $($seed.Branch)", 'push branch and open PR')) { continue }
        Invoke-Native git @('-C', $work, 'switch', '--quiet', '-C', $seed.Branch, $baseSha) | Out-Null
        foreach ($file in $seed.Files) {
            $target = Join-Path $work $file
            New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
            $text = [IO.File]::ReadAllText((Join-Path $seeds "$($seed.Kind)/$file")).Replace("`r`n", "`n")
            [IO.File]::WriteAllText($target, $text, [Text.UTF8Encoding]::new($false))
        }
        Invoke-Native git (@('-C', $work, 'add', '--') + $seed.Files) | Out-Null
        $previous = @{ A = $env:GIT_AUTHOR_DATE; C = $env:GIT_COMMITTER_DATE }
        try {
            if ($seed.Backdate) {
                $env:GIT_AUTHOR_DATE = $env:GIT_COMMITTER_DATE = (Get-Date).AddDays(-$StaleDays).ToString('yyyy-MM-ddTHH:mm:sszzz')
            }
            Invoke-Native git (@($git) + @('-C', $work, 'commit', '--quiet', '-m', $seed.Title, '-m', $coAuthor)) | Out-Null
        } finally { $env:GIT_AUTHOR_DATE = $previous.A; $env:GIT_COMMITTER_DATE = $previous.C }
        Invoke-Native git (@($git) + @('-C', $work, 'push', '--quiet', 'origin', "HEAD:refs/heads/$($seed.Branch)")) | Out-Null
        $bodyFile = Join-Path $work '.pr-body.md'
        [IO.File]::WriteAllText($bodyFile, $seed.Body, [Text.UTF8Encoding]::new($false))
        try {
            $url = Invoke-Native gh @('pr', 'create', '--repo', $Repository, '--base', $base, '--head', $seed.Branch,
                '--title', $seed.Title, '--body-file', $bodyFile)
        } catch {
            throw "Pushed $($seed.Branch) but the PR wasn't opened ($_). Run Reset-Demo.ps1 to remove the branch, then reseed."
        } finally { Remove-Item -LiteralPath $bodyFile -ErrorAction SilentlyContinue }
        Write-Output "  [$($seed.Kind)] $url"
    }
} finally {
    if (Test-Path -LiteralPath $work) { Remove-Item -LiteralPath $work -Recurse -Force }
}
