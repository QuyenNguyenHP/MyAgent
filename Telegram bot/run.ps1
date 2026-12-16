# Chạy bot và tự khởi động lại nếu nó dừng/crash.
$ErrorActionPreference = 'Continue'
$dir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $dir
$py = Join-Path $dir '.venv\Scripts\python.exe'
$env:PYTHONIOENCODING = 'utf-8'

while ($true) {
    Add-Content -Path (Join-Path $dir 'runner.log') -Value "$(Get-Date -Format s) starting bot"
    & $py (Join-Path $dir 'bot.py') *>> (Join-Path $dir 'runner.log')
    Add-Content -Path (Join-Path $dir 'runner.log') -Value "$(Get-Date -Format s) bot exited ($LASTEXITCODE), restarting in 10s"
    Start-Sleep -Seconds 10
}
