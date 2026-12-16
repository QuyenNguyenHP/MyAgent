# Register the bot to run hidden at every Windows logon, and start it now.
# Remove: Unregister-ScheduledTask -TaskName ClaudeWhatsAppBot -Confirm:$false
# Link WhatsApp FIRST by running `node bot.mjs` once and scanning the QR.
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
$name = 'ClaudeWhatsAppBot'
$node = (Get-Command node).Source

$action = New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$dir\run.ps1`"" `
    -WorkingDirectory $dir
$trigger = New-ScheduledTaskTrigger -AtLogOn -User $env:USERNAME
$settings = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries `
    -ExecutionTimeLimit ([TimeSpan]::Zero) -RestartCount 999 -RestartInterval (New-TimeSpan -Minutes 1) `
    -MultipleInstances IgnoreNew -StartWhenAvailable

Register-ScheduledTask -TaskName $name -Action $action -Trigger $trigger -Settings $settings `
    -Description "Claude Code WhatsApp bot (24/7), node: $node" -Force | Out-Null
Start-ScheduledTask -TaskName $name
Write-Host "Installed and started task '$name'. Log: $dir\bot.log"
