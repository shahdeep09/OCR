# Registers a Windows scheduled task that runs auto-sync.ps1 every 15 minutes.
# Run once in PowerShell:  powershell -ExecutionPolicy Bypass -File "D:\Local OCR\scripts\install-auto-sync.ps1"
# Remove later with:        Unregister-ScheduledTask -TaskName "OCR Auto Sync" -Confirm:$false

param([int]$Minutes = 15)

$script = Join-Path $PSScriptRoot "auto-sync.ps1"
$action  = New-ScheduledTaskAction -Execute "powershell.exe" `
    -Argument "-NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$script`""
$trigger = New-ScheduledTaskTrigger -Once -At (Get-Date) `
    -RepetitionInterval (New-TimeSpan -Minutes $Minutes)
$settings = New-ScheduledTaskSettingsSet -StartWhenAvailable -DontStopIfGoingOnBatteries -AllowStartIfOnBatteries

Register-ScheduledTask -TaskName "OCR Auto Sync" -Action $action -Trigger $trigger `
    -Settings $settings -Description "Sync D:\Local OCR with GitHub" -Force | Out-Null

Write-Host "Installed. Syncs every $Minutes min. Log: D:\Projects\logs\ocr-auto-sync.log"
