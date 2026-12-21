[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]*/[a-zA-Z0-9_.-]+$')]
    [string]$Repository,

    [switch]$Labels,

    [ValidateSet('setup', 'live', 'after-feedback')]
    [string[]]$Issues,

    [switch]$ReviewPr,

    [ValidatePattern('^[a-z0-9][a-z0-9-]{0,30}$')]
    [string]$RunId = (Get-Date -Format 'yyyyMMdd-HHmm'),

    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$Marker = '<!-- automations-demo -->'
$here = Join-Path $PSScriptRoot 'extras'

if (-not ($Labels -or $Issues -or $ReviewPr)) {
    throw 'Choose what to seed: -Labels, -Issues setup|live|after-feedback, and/or -ReviewPr.'
}

function Invoke-GitHub([string]$Method, [string]$Endpoint, [hashtable]$Fields = @{}) {
    $fieldArgs = foreach ($key in $Fields.Keys) { '-f'; "$key=$($Fields[$key])" }
    $result = & gh api --hostname github.com --method $Method $Endpoint @fieldArgs
    if ($LASTEXITCODE -ne 0) { throw "GitHub $Method failed: $Endpoint" }
    if ($result) { $result | ConvertFrom-Json }
}

$repo = Invoke-GitHub GET "repos/$Repository"
if ($repo.full_name -ne $Repository -or $repo.visibility -notin @('private', 'internal')) {
    throw 'Seeding is limited to the exact private or internal sandbox named in -Repository.'
}
if ($Repository -eq 'SandraAhlgrimm/devops-with-github-sandbox') {
    throw 'The extras need the Mugshot sample on main. Use a separate sandbox; devops-with-github-sandbox keeps Ring Toss as its only app.'
}

$plan = [Collections.Generic.List[object]]::new()

if ($Labels) {
    $existing = @(Invoke-GitHub GET "repos/$Repository/labels?per_page=100" | ForEach-Object name)
    foreach ($label in (Get-Content -Raw (Join-Path $here 'labels.json') | ConvertFrom-Json).labels) {
        if ($label.name -in $existing) { continue }
        $plan.Add([pscustomobject]@{ What = "create label $($label.name)"; Do = {
            param($l) Invoke-GitHub POST "repos/$Repository/labels" @{ name = $l.name; color = $l.color; description = $l.description } | Out-Null
        }; Arg = $label })
    }
}

if ($Issues) {
    $openTitles = @(Invoke-GitHub GET "repos/$Repository/issues?state=open&per_page=100" |
        Where-Object { -not $_.pull_request -and $_.body -and $_.body.Contains($Marker) } | ForEach-Object title)
    foreach ($issue in (Get-Content -Raw (Join-Path $here 'seed-issues.json') | ConvertFrom-Json).issues) {
        if ($issue.phase -notin $Issues -or $issue.title -in $openTitles) { continue }
        $plan.Add([pscustomobject]@{ What = "open issue $($issue.id): $($issue.title)"; Do = {
            param($i) $created = Invoke-GitHub POST "repos/$Repository/issues" @{ title = $i.title; body = "$($i.body)`n`n$Marker" }
            Write-Output "  -> $($created.html_url)"
        }; Arg = $issue })
    }
}

if ($ReviewPr) {
    $branch = "review-demo/$RunId"
    $plan.Add([pscustomobject]@{ What = "create branch $branch with extras/review-pr/cart.mjs and open PR 'Add discount codes at checkout'"; Do = {
        param($b)
        $base = $repo.default_branch
        $baseSha = (Invoke-GitHub GET "repos/$Repository/git/ref/heads/$base").object.sha
        $current = Invoke-GitHub GET "repos/$Repository/contents/cart.mjs?ref=$base"
        Invoke-GitHub POST "repos/$Repository/git/refs" @{ ref = "refs/heads/$b"; sha = $baseSha } | Out-Null
        try {
        $text = [IO.File]::ReadAllText((Join-Path $here 'review-pr/cart.mjs')).Replace("`r`n", "`n")
        $baseText = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String(($current.content -replace '\s', '')))
        if ($baseText.Contains("`r`n")) { $text = $text.Replace("`n", "`r`n") }
        $content = [Convert]::ToBase64String([Text.UTF8Encoding]::new($false).GetBytes($text))
        Invoke-GitHub PUT "repos/$Repository/contents/cart.mjs" @{
            message = 'Add discount codes at checkout'; content = $content; sha = $current.sha; branch = $b } | Out-Null
        $body = "Adds WELCOME10 and STAFF50 discount codes. totalCents takes an optional code.`n`nCloses the discount codes feature request.`n`n$Marker"
        $pr = Invoke-GitHub POST "repos/$Repository/pulls" @{ title = 'Add discount codes at checkout'; head = $b; base = $base; body = $body }
        } catch {
            throw "Created refs/heads/$b but the PR wasn't opened ($_). Run Reset-Extras.ps1 to remove the leftover branch, then seed with a new -RunId."
        }
        Write-Output "  -> $($pr.html_url)  (add the ai-review label on stage)"
    }; Arg = $branch })
}

if (-not $plan.Count) { Write-Output 'Nothing to seed; everything requested already exists.'; return }
foreach ($step in $plan) {
    Write-Output "${Repository}: $($step.What)"
    if ($Apply -and $PSCmdlet.ShouldProcess($Repository, $step.What)) { & $step.Do $step.Arg }
}
if (-not $Apply) { Write-Output 'Preview only; nothing changed. Add -Apply after checking the plan.' }
