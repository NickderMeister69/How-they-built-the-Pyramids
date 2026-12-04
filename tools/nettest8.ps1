# Mehrspieler-Test mit 8 echten Instanzen (Host + 7 Gäste), alle headless. Dauert ca. 1 Minute.
# Jeder Gast tritt bei, läuft zu einem eigenen Platz und meldet, wie viele Spieler er sieht.
# Ziel: HOST_MAX_ROSTER 8 und bei jedem Gast "roster=8 players=8".
# Aufruf:  .\tools\nettest8.ps1
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
Remove-Item "$env:APPDATA\Godot\app_userdata\*\saves\autotest_acht.json*" -ErrorAction SilentlyContinue
$hostLog = Join-Path $env:TEMP "pyr8_host.log"
$h = Start-Process -FilePath $g -ArgumentList "--headless --path . -- --host autotest_acht --autotest --joinonly" -RedirectStandardOutput $hostLog -PassThru -NoNewWindow
Start-Sleep -Seconds 6
$gaeste = @()
$logs = @()
for ($i = 1; $i -le 7; $i++) {
	$log = Join-Path $env:TEMP "pyr8_c$i.log"
	$logs += $log
	$gaeste += Start-Process -FilePath $g -ArgumentList "--headless --path . -- --join 127.0.0.1:24680 --autotest --joinonly --name C$i --pid c${i}_acht" -RedirectStandardOutput $log -PassThru -NoNewWindow
}
$h.WaitForExit(90000) | Out-Null
foreach ($p in $gaeste) { $p.WaitForExit(20000) | Out-Null; if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
if (-not $h.HasExited) { Stop-Process -Id $h.Id -Force }
Select-String -Path $hostLog -Pattern "HOST_MAX_ROSTER"
Select-String -Path $logs -Pattern "^CLIENT "
Select-String -Path (@($hostLog) + $logs) -Pattern "SCRIPT ERROR|FAIL"
