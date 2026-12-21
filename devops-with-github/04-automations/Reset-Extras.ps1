[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]*/[a-zA-Z0-9_.-]+$')]
    [string]$Repository,

    [switch]$DeleteLabels,

    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$Marker = '<!-- automations-demo -->'
$here = Join-Path $PSScriptRoot 'extras'

function Invoke-GitHub([string]$Method, [string]$Endpoint, [hashtable]$Fields = @{}) {
    $fieldArgs = foreach ($key in $Fields.Keys) { '-f'; "$key=$($Fields[$key])" }
    $result = & gh api --hostname github.com --method $Method $Endpoint @fieldArgs
    if ($LASTEXITCODE -ne 0) { throw "GitHub $Method failed: $Endpoint" }
    if ($result) { $result | ConvertFrom-Json }
}

$plan = [Collections.Generic.List[object]]::new()

$feedback = Join-Path $here 'feedback.md'
$template = Join-Path $here 'feedback.template.md'
if ((Get-Content -Raw $feedback) -cne (Get-Content -Raw $template)) {
    $plan.Add([pscustomobject]@{ Target = 'local'; Kind = 'feedback'; What = 'restore extras/feedback.md from feedback.template.md' })
}

if ($Repository) {
    $repo = Invoke-GitHub GET "repos/$Repository"
    if ($repo.full_name -ne $Repository -or $repo.visibility -notin @('private', 'internal')) {
        throw 'Reset is limited to the exact private or internal sandbox named in -Repository.'
    }

    $marked = @(Invoke-GitHub GET "repos/$Repository/issues?state=open&per_page=100" |
        Where-Object { $_.body -and $_.body.Contains($Marker) })

    foreach ($item in $marked | Where-Object { -not $_.pull_request }) {
        $plan.Add([pscustomobject]@{ Target = $Repository; Kind = 'issue'; Number = $item.number
            What = "close issue #$($item.number): $($item.title)" })
    }

    foreach ($item in $marked | Where-Object { $_.pull_request }) {
        $pr = Invoke-GitHub GET "repos/$Repository/pulls/$($item.number)"
        $head = $pr.head.ref
        if ($pr.number -ne $item.number -or $pr.base.repo.full_name -ne $Repository -or
            $pr.head.repo.full_name -ne $Repository -or $pr.merged -ne $false -or
            $head -cnotmatch '^review-demo/[a-z0-9][a-z0-9-]*$' -or $pr.head.sha -cnotmatch '^[a-f0-9]{40,64}$') {
            Write-Warning "Skipping PR #$($item.number): not an unmerged same-repository review-demo PR."
            continue
        }
        $plan.Add([pscustomobject]@{ Target = $Repository; Kind = 'pr'; Number = $pr.number
            Ref = "refs/heads/$head"; Sha = $pr.head.sha; What = "close PR #$($pr.number) and delete refs/heads/$head" })
    }

    $planned = @($plan | Where-Object Kind -eq 'pr' | ForEach-Object Ref)
    $openHeads = @(Invoke-GitHub GET "repos/$Repository/pulls?state=open&per_page=100" | ForEach-Object { "refs/heads/$($_.head.ref)" })
    foreach ($branch in @(Invoke-GitHub GET "repos/$Repository/git/matching-refs/heads/review-demo/")) {
        if ($branch.ref -cnotmatch '^refs/heads/review-demo/[a-z0-9][a-z0-9-]*$' -or $branch.ref -in $planned -or
            $branch.ref -in $openHeads -or $branch.ref -eq "refs/heads/$($repo.default_branch)") { continue }
        $plan.Add([pscustomobject]@{ Target = $Repository; Kind = 'branch'; Ref = $branch.ref; Sha = $branch.object.sha
            What = "delete leftover $($branch.ref) (no open PR)" })
    }

    if ($DeleteLabels) {
        $existing = @(Invoke-GitHub GET "repos/$Repository/labels?per_page=100")
        $custom = (Get-Content -Raw (Join-Path $here 'labels.json') | ConvertFrom-Json).labels | Where-Object custom
        foreach ($label in $custom) {
            $match = $existing | Where-Object { $_.name -ceq $label.name }
            if (-not $match) { continue }
            if ($match.description -cne $label.description) {
                Write-Warning "Keeping label $($label.name): its description differs, so the demo didn't create it."
                continue
            }
            $plan.Add([pscustomobject]@{ Target = $Repository; Kind = 'label'; Name = $label.name; What = "delete label $($label.name)" })
        }
    }
}

if (-not $plan.Count) { Write-Output 'Already clean.'; return }
foreach ($step in $plan) {
    Write-Output "$($step.Target): $($step.What)"
    if (-not $Apply -or -not $PSCmdlet.ShouldProcess($step.Target, $step.What)) { continue }
    switch ($step.Kind) {
        'feedback' { Copy-Item -LiteralPath $template -Destination $feedback -Force }
        'issue' {
            Invoke-GitHub PATCH "repos/$Repository/issues/$($step.Number)" @{ state = 'closed'; state_reason = 'not_planned' } | Out-Null
        }
        'label' { Invoke-GitHub DELETE "repos/$Repository/labels/$([uri]::EscapeDataString($step.Name))" | Out-Null }
        'branch' {
            & git push "--force-with-lease=$($step.Ref):$($step.Sha)" "https://github.com/$Repository.git" ":$($step.Ref)"
            if ($LASTEXITCODE -ne 0) { throw "Failed to delete $($step.Ref). Inspect the branch before retrying." }
        }
        'pr' {
            Invoke-GitHub PATCH "repos/$Repository/pulls/$($step.Number)" @{ state = 'closed' } | Out-Null
            & git push "--force-with-lease=$($step.Ref):$($step.Sha)" "https://github.com/$Repository.git" ":$($step.Ref)"
            if ($LASTEXITCODE -ne 0) { throw "Closed PR #$($step.Number) but failed to delete $($step.Ref). Inspect the branch before retrying." }
        }
    }
}
if (-not $Apply) { Write-Output 'Preview only; nothing changed. Add -Apply after checking the plan.' }
