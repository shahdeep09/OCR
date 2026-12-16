# Project notes for Claude

## Local working copy
- On the Windows PC, the project lives at `D:\Local OCR`, which mirrors this GitHub repo (`shahdeep09/OCR`).
- Run `git pull` before starting work and `git push` when done.

## Windows machine: use the D drive only, never C
- Put everything under `D:\` (for example `D:\Projects\…`): scratch files, temp folders, logs, test data and installs.
- Temp folders (`CLAUDE_CODE_TMPDIR`, `TEMP`, `TMP`) point to `D:\Projects\claude-temp`.
- This is set in `D:\ClaudeData\.claude\settings.json`.
- Older temp files from `C:\Users\Admin\AppData\Local\Temp\claude` were copied to `D:\Projects\claude-temp`.
- Do not create or write files on `C:\`. Install tools (pip, npm, models, binaries) to D: paths too.
- This rule is for the Windows PC. Cloud sessions run on Linux, where it does not apply.

## Auto-sync
- `scripts/auto-sync.ps1` commits, pulls and pushes `D:\Local OCR` every 15 minutes, using a Windows scheduled task set up by `scripts/install-auto-sync.ps1`.
- Log: `D:\Projects\logs\ocr-auto-sync.log`.
- Git does not back up `outputs/`, `inbox/` or `backend/jobs.db`, because `.gitignore` keeps them out. The repo is public, so OCR data must never be committed.
