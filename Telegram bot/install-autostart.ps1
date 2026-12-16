# Đăng ký bot chạy ngầm mỗi khi bạn đăng nhập Windows, và khởi động ngay.
# Gỡ: Unregister-ScheduledTask -TaskName ClaudeTelegramBot -Confirm:$false
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$name = 'ClaudeTelegramBot'

$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dir\run.ps1`"" `
    -WorkingDirectory $dir
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) `
    -MultipleInstances IgnoreNew -StartWhenAvailable

Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Settings $settings `
    -Description 'Claude Code Telegram bot (24/7)' -Force | Out-Null
Start-ScheduledTask -TaskName $name
Write-Host "Installed and started task '$name'. Log: $dir\bot.log"
