param(
    [Parameter(Mandatory)]
    [ValidatePattern('^[A-Za-z0-9-]+$')]
    [string]$ForkOwner
)

$ErrorActionPreference = 'Stop'
$sourceBranch = 'docs/7-booking-job-migration'
$submissionBranch = "$sourceBranch-submission"
$sourceBase = '148080b68d02005f5e9376396892e6d3607568c7'
$source = 'git@github.com:viteokB/team-water-is-good.git'
$upstream = 'git@github.com:AIProgramIngeneering2026/team-water-is-good.git'
$expectedOrigin = @(
    "git@github.com:${ForkOwner}/team-water-is-good.git",
    "https://github.com/${ForkOwner}/team-water-is-good.git",
    "ssh://git@github.com/${ForkOwner}/team-water-is-good.git"
)

if ($ForkOwner -eq 'AIProgramIngeneering2026') {
    throw 'Set ForkOwner to your personal GitHub username.'
}
$prefix = git rev-parse --show-prefix
if ($LASTEXITCODE -ne 0 -or $prefix) { throw 'Run this script from the root of your clone.' }
$pushUrl = @(git remote get-url --push --all origin)
if ($LASTEXITCODE -ne 0 -or $pushUrl.Count -ne 1 -or $pushUrl[0] -notin $expectedOrigin) {
    throw 'Run this script from your personal fork with origin pointing to that fork.'
}
$changes = git status --porcelain
if ($LASTEXITCODE -ne 0 -or $changes) { throw 'Start with a clean working tree.' }

git fetch --no-tags $upstream refs/heads/main
if ($LASTEXITCODE -ne 0) { throw 'Could not fetch the team main branch.' }
$targetBase = git rev-parse --verify 'FETCH_HEAD^{commit}'
if ($LASTEXITCODE -ne 0) { throw 'Could not resolve the team main commit.' }

git fetch --no-tags $source "refs/heads/$sourceBranch"
if ($LASTEXITCODE -ne 0) { throw 'Could not fetch the practice branch.' }
$sourceTip = git rev-parse --verify 'FETCH_HEAD^{commit}'
if ($LASTEXITCODE -ne 0) { throw 'Could not resolve the practice branch commit.' }
git merge-base --is-ancestor $sourceBase $sourceTip
if ($LASTEXITCODE -ne 0 -or $sourceTip -eq $sourceBase) {
    throw 'Unexpected source branch history.'
}

$patch = [IO.Path]::GetTempFileName()
try {
    git diff --binary "--output=$patch" $sourceBase $sourceTip --
    if ($LASTEXITCODE -ne 0 -or (Get-Item -LiteralPath $patch).Length -eq 0) {
        throw 'Could not create a patch with the practice changes.'
    }

    $existingBranch = git branch --list $submissionBranch
    if ($LASTEXITCODE -ne 0) { throw 'Could not list local branches.' }
    if ($existingBranch) {
        git merge-base --is-ancestor $submissionBranch $targetBase
        if ($LASTEXITCODE -ne 0) { throw "Existing branch $submissionBranch has commits outside team main." }
        git switch $submissionBranch
        if ($LASTEXITCODE -ne 0) { throw "Could not switch to $submissionBranch." }
        git merge --ff-only $targetBase
        if ($LASTEXITCODE -ne 0) { throw "Could not update $submissionBranch to team main." }
    } else {
        git switch -c $submissionBranch $targetBase
        if ($LASTEXITCODE -ne 0) { throw "Could not create $submissionBranch." }
    }

    git apply --3way --index $patch
    if ($LASTEXITCODE -ne 0) { throw 'Git could not apply the changes cleanly. Inspect git status and resolve any conflicts.' }
    git diff --cached --stat
    if ($LASTEXITCODE -ne 0) { throw 'Could not show staged changes.' }
    Write-Output "Review and test the staged changes on $submissionBranch, then commit with your own Git identity."
} finally {
    Remove-Item -LiteralPath $patch
}
