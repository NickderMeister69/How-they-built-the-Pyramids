# Netzwerktest mit der fertigen PyramidCoop.exe (Host und Gast sind beide die EXE, headless).
# Prüft, dass das ausgelieferte Spiel selbst hosten, beitreten und zusammen spielen kann. Dauert ca. 4 Minuten.
# Vorher .\tools\build.ps1 ausführen. Ziel: HOST_HASH = CLIENT_HASH, fails=0, PASS wie bei nettest.ps1.
# Aufruf:  .\tools\exetest.ps1
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$exe = Join-Path $root "PyramidCoop.exe"
if (-not (Test-Path $exe)) { "FEHLER: PyramidCoop.exe fehlt - erst .\tools\build.ps1"; exit 1 }
"EXE: Version " + (Get-Item $exe).VersionInfo.FileVersion
Remove-Item "$env:APPDATA\Godot\app_userdata\*\saves\autotest_exe.json*" -ErrorAction SilentlyContinue
Remove-Item "$env:APPDATA\PyramidCoop\saves\autotest_exe.json*" -ErrorAction SilentlyContinue
$hostLog = Join-Path $env:TEMP "pyrexe_host.log"
$gastLog = Join-Path $env:TEMP "pyrexe_gast.log"
$h = Start-Process -FilePath $exe -ArgumentList "--headless -- --host autotest_exe --autotest" -RedirectStandardOutput $hostLog -PassThru -NoNewWindow
Start-Sleep -Seconds 6
$c = Start-Process -FilePath $exe -ArgumentList "--headless -- --join 127.0.0.1:24680 --autotest --name Gast --pid gast_autotest" -RedirectStandardOutput $gastLog -PassThru -NoNewWindow
$c.WaitForExit(420000) | Out-Null
if (-not $c.HasExited) { Stop-Process -Id $c.Id -Force; "FEHLER: Gast hing fest" }
Start-Sleep -Seconds 4
if (-not $h.HasExited) { Stop-Process -Id $h.Id -Force }
Select-String -Path $gastLog, $hostLog -Pattern "HASH"
"PASS: " + (Select-String -Path $gastLog -Pattern "^PASS").Count
Select-String -Path $gastLog, $hostLog -Pattern "FAIL|SCRIPT ERROR"
