# Windows-EXE bauen (braucht die Godot-Exportvorlagen 4.7.2). Ergebnis: PyramidCoop.exe im Hauptordner
# (per .gitignore vom Commit ausgenommen) und eine Kopie in build\windows\.
# Seit 0.9.27 bricht das Skript mit "FEHLER" ab, wenn der Export scheitert, die EXE nicht neu geschrieben
# wurde oder ihre Version nicht zu Cfg.GAME_VERSION passt (vorher musste man den Zeitstempel selbst prüfen).
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
$root = Split-Path $PSScriptRoot -Parent
Set-Location $root
$start = Get-Date
& $g --headless --path . --export-release "Windows Desktop" PyramidCoop.exe
$code = $LASTEXITCODE
if ($code -ne 0) { "FEHLER: Export endete mit Code $code"; exit 1 }
if (-not (Test-Path PyramidCoop.exe)) { "FEHLER: PyramidCoop.exe wurde nicht erzeugt"; exit 1 }
$exe = Get-Item PyramidCoop.exe
if ($exe.LastWriteTime -lt $start) { "FEHLER: PyramidCoop.exe ist alt ($($exe.LastWriteTime)) - Export fehlgeschlagen? Exportvorlagen 4.7.2 installiert?"; exit 1 }
$m = Select-String -Path scripts\core\Cfg.gd -Pattern 'GAME_VERSION := "([^"]+)"'
$want = $m.Matches[0].Groups[1].Value + ".0"
if ($exe.VersionInfo.FileVersion -ne $want) { "FEHLER: EXE hat Version $($exe.VersionInfo.FileVersion), Cfg.GAME_VERSION verlangt $want (export_presets.cfg hochzaehlen)"; exit 1 }
New-Item -ItemType Directory -Force build\windows | Out-Null
Copy-Item PyramidCoop.exe build\windows\PyramidCoop.exe -Force
Get-FileHash PyramidCoop.exe -Algorithm MD5
"EXE: Version $($exe.VersionInfo.FileVersion), geschrieben $($exe.LastWriteTime) - OK"
