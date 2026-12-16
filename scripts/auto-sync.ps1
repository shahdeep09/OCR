# Auto-sync D:\Local OCR with GitHub.
# Commits local code changes, pulls remote changes, pushes. Safe to run often.
# Only files git tracks are synced: .gitignore keeps outputs/, inbox/ and jobs.db out.
# Stops (does not force anything) if a merge conflict happens; check the log.

param(
    [string]$RepoDir = "D:\Local OCR",
    [string]$LogDir  = "D:\Projects\logs"
)

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null
$log = Join-Path $LogDir "ocr-auto-sync.log"
function Log($msg) { "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss')  $msg" | Add-Content -Path $log }

Set-Location $RepoDir

# Do nothing while a merge or rebase is unfinished.
if ((Test-Path ".git\MERGE_HEAD") -or (Test-Path ".git\rebase-merge") -or (Test-Path ".git\rebase-apply")) {
    Log "SKIP: unfinished merge/rebase in $RepoDir. Fix it by hand."
    exit 1
}

$branch = (git rev-parse --abbrev-ref HEAD).Trim()

# 1. Commit local changes.
git add -A
git diff --cached --quiet
if ($LASTEXITCODE -ne 0) {
    git commit -q -m "auto-sync: $env:COMPUTERNAME $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    Log "Committed local changes on $branch."
}

# 2. Pull remote changes (merge, never rebase or force).
git pull --no-rebase --no-edit -q origin $branch 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    git merge --abort 2>$null
    Log "ERROR: pull failed (conflict or network). Local commits kept. Run 'git pull' by hand."
    exit 1
}

# 3. Push.
git push -q origin $branch 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Log "ERROR: push failed. Will retry next run."
    exit 1
}
Log "OK: $branch in sync."
