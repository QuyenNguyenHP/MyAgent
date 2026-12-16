# Run the bot and restart it whenever it stops or crashes.
$ErrorActionPreference = 'Continue'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $dir
$log = Join-Path $dir 'runner.log'

while ($true) {
    Add-Content -Path $log -Value "$(Get-Date -Format s) starting bot"
    & node (Join-Path $dir 'bot.mjs') *>> $log
    Add-Content -Path $log -Value "$(Get-Date -Format s) bot exited ($LASTEXITCODE), restarting in 10s"
    Start-Sleep -Seconds 10
}
