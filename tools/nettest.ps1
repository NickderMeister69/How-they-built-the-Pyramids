# Netzwerktest mit zwei echten Instanzen (Host + Gast). Dauert ca. 4 Minuten.
# Aufruf:  powershell -ExecutionPolicy Bypass -File tools\nettest.ps1
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
Remove-Item "$env:APPDATA\Godot\app_userdata\*\saves\autotest_welt.json*" -ErrorAction SilentlyContinue
$hostLog = Join-Path $env:TEMP "pyr_host.log"
$gastLog = Join-Path $env:TEMP "pyr_gast.log"
$h = Start-Process -FilePath $g -ArgumentList "--headless --path . -- --host autotest_welt --autotest" -RedirectStandardOutput $hostLog -PassThru -NoNewWindow
Start-Sleep -Seconds 6
& $g --headless --path . -- --join 127.0.0.1:24680 --autotest --name Gast --pid gast_autotest *> $gastLog
Start-Sleep -Seconds 4
if (-not $h.HasExited) { Stop-Process -Id $h.Id -Force }
Select-String -Path $gastLog, $hostLog -Pattern "HASH"
"PASS: " + (Select-String -Path $gastLog -Pattern "^PASS").Count
Select-String -Path $gastLog, $hostLog -Pattern "FAIL|SCRIPT ERROR"
