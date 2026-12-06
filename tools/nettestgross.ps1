# Beitrittstest mit der Großen Pyramide (43 Schichten, 105.995 Ziegel): Host + 2 Gäste, alle headless, ca. 1 Minute.
# Ziel: HOST_MAX_ROSTER 3 ... layers=43 und bei jedem Gast "roster=3 players=3 layers=43 total=105995 placed=105995".
# Aufruf:  .\tools\nettestgross.ps1
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
Remove-Item "$env:APPDATA\Godot\app_userdata\*\saves\autotest_gross.json*" -ErrorAction SilentlyContinue
$hostLog = Join-Path $env:TEMP "pyrg_host.log"
$h = Start-Process -FilePath $g -ArgumentList "--headless --path . -- --host autotest_gross --layers 43 --autotest --joinonly" -RedirectStandardOutput $hostLog -PassThru -NoNewWindow
Start-Sleep -Seconds 6
$gaeste = @()
$logs = @()
for ($i = 1; $i -le 2; $i++) {
	$log = Join-Path $env:TEMP "pyrg_c$i.log"
	$logs += $log
	$gaeste += Start-Process -FilePath $g -ArgumentList "--headless --path . -- --join 127.0.0.1:24680 --autotest --joinonly --name C$i --pid c${i}_gross" -RedirectStandardOutput $log -PassThru -NoNewWindow
}
$h.WaitForExit(90000) | Out-Null
foreach ($p in $gaeste) { $p.WaitForExit(20000) | Out-Null; if (-not $p.HasExited) { Stop-Process -Id $p.Id -Force } }
if (-not $h.HasExited) { Stop-Process -Id $h.Id -Force }
Select-String -Path $hostLog -Pattern "HOST_MAX_ROSTER"
Select-String -Path $logs -Pattern "^CLIENT "
Select-String -Path (@($hostLog) + $logs) -Pattern "SCRIPT ERROR|FAIL"
