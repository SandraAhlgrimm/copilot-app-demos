[CmdletBinding(SupportsShouldProcess)]
param(
    [ValidatePattern('^[a-zA-Z0-9][a-zA-Z0-9-]*/[a-zA-Z0-9_.-]+$')]
    [string]$Repository = 'SandraAhlgrimm/devops-with-github-sandbox',

    [switch]$Apply
)

$ErrorActionPreference = 'Stop'
$Marker = '<!-- repo-audit-demo -->'
# The only resources this script may touch. The Stacked PRs demo in the same repo is never in scope.
$Branches = @('repo-audit-demo/health-endpoint', 'repo-audit-demo/lan-play', 'repo-audit-demo/port-troubleshooting')

function Read-GitHubJson([string]$Endpoint) {
    $result = & gh api --hostname github.com --method GET $Endpoint
    if ($LASTEXITCODE -ne 0) { throw "GitHub read failed: $Endpoint" }
    $result | ConvertFrom-Json
}

$repo = Read-GitHubJson "repos/$Repository"
if ($repo.full_name -ne $Repository -or $repo.visibility -notin @('private', 'internal')) {
    throw 'Reset is limited to the exact private or internal sandbox named in -Repository.'
}
$owner = $Repository.Split('/')[0]

$plan = [Collections.Generic.List[object]]::new()
foreach ($branch in $Branches) {
    $ref = "refs/heads/$branch"
    $remoteRef = Read-GitHubJson "repos/$Repository/git/matching-refs/heads/$branch" | Where-Object ref -CEQ $ref
    $prs = @(Read-GitHubJson "repos/$Repository/pulls?state=open&head=$([uri]::EscapeDataString("${owner}:$branch"))&per_page=100" |
        Where-Object { $_.head.ref -ceq $branch })
    foreach ($pr in $prs) {
        if ($pr.head.repo.full_name -ne $Repository -or $pr.base.repo.full_name -ne $Repository -or
            -not $pr.body -or -not $pr.body.Contains($Marker)) {
            throw "Open PR #$($pr.number) uses $branch but isn't a marked demo PR. Inspect it before resetting."
        }
        if ($remoteRef -and $pr.head.sha -cne $remoteRef.object.sha) {
            throw "Head of $branch moved since PR #$($pr.number) was read. Inspect it before resetting."
        }
        $plan.Add([pscustomobject]@{ Kind = 'pr'; Number = $pr.number; What = "close PR #$($pr.number): $($pr.title)" })
    }
    if ($remoteRef) {
        if ($remoteRef.object.sha -cnotmatch '^[a-f0-9]{40,64}$') { throw "Unexpected SHA for $ref." }
        $plan.Add([pscustomobject]@{ Kind = 'branch'; Ref = $ref; Sha = $remoteRef.object.sha; What = "delete $ref" })
    }
}

if (-not $plan.Count) { Write-Output "${Repository}: already clean."; return }
foreach ($step in $plan) {
    Write-Output "${Repository}: $($step.What)"
    if (-not $Apply -or -not $PSCmdlet.ShouldProcess($Repository, $step.What)) { continue }
    if ($step.Kind -eq 'pr') {
        & gh api --hostname github.com --method PATCH "repos/$Repository/pulls/$($step.Number)" -f state=closed --silent
        if ($LASTEXITCODE -ne 0) { throw "Failed to close PR #$($step.Number)." }
    } else {
        & git -c credential.helper= -c 'credential.helper=!gh auth git-credential' push --quiet `
            "--force-with-lease=$($step.Ref):$($step.Sha)" "https://github.com/$Repository.git" ":$($step.Ref)"
        if ($LASTEXITCODE -ne 0) { throw "Failed to delete $($step.Ref). Inspect the branch before retrying." }
    }
}
if (-not $Apply) { Write-Output 'Preview only; nothing changed. Add -Apply after checking the targets.' }
