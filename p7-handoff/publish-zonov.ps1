param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9-]+$')]
    [string]$ForkOwner
)

$ErrorActionPreference = 'Stop'
$branch = 'docs/7-booking-job-migration'
$source = 'git@github.com:viteokB/team-water-is-good.git'
$expectedOrigin = @(
    "git@github.com:${ForkOwner}/team-water-is-good.git",
    "https://github.com/${ForkOwner}/team-water-is-good.git",
    "ssh://git@github.com/${ForkOwner}/team-water-is-good.git"
)

if ($ForkOwner -eq 'AIProgramIngeneering2026') {
    throw 'Set ForkOwner to your personal GitHub username.'
}

$pushUrl = @(git remote get-url --push --all origin)
if ($LASTEXITCODE -ne 0 -or $pushUrl.Count -ne 1 -or $pushUrl[0] -notin $expectedOrigin) {
    throw 'Run this script from your personal fork with origin pointing to that fork.'
}

git fetch --no-tags $source "refs/heads/$branch"
if ($LASTEXITCODE -ne 0) { throw 'Could not fetch the practice branch.' }
$commit = git rev-parse --verify 'FETCH_HEAD^{commit}'
if ($LASTEXITCODE -ne 0) { throw 'Could not resolve the fetched commit.' }
if ($commit.StartsWith('148080b', [StringComparison]::Ordinal)) { throw 'The practice branch does not contain changes yet.' }

git push origin "${commit}:refs/heads/$branch"
if ($LASTEXITCODE -ne 0) { throw 'Push failed. Check access and whether your branch already has other commits.' }
