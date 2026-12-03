# Logik-Tests + Ladeprüfung.  Aufruf im Projektordner:  .\tools\test.ps1  (oder powershell -ExecutionPolicy Bypass -File tools\test.ps1)
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
Set-Location (Split-Path $PSScriptRoot -Parent)
& $g --headless --path . --editor --quit | Out-Null          # Klassen-Cache auffrischen
& $g --headless --path . -s res://tests/check_load.gd
$o = & $g --headless --path . -s res://tests/run_tests.gd 2>&1 | Out-String
$o -split "`n" | Select-String -Pattern "FAIL|SCRIPT ERROR|ERGEBNIS"
# Zählung für die Commit-Zeile (test.ps1 meldet „0 Fehler“ sonst auch bei Kompilierfehlern)
$p = ([regex]::Matches($o, 'PASS')).Count
$f = ([regex]::Matches($o, 'FAIL')).Count
$e = ([regex]::Matches($o, 'SCRIPT ERROR')).Count
"ZAEHLUNG: PASS=$p FAIL=$f SCRIPT_ERROR=$e  ->  $p/$($p + $f) Logik"
