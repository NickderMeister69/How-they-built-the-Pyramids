# Logik-Tests + Ladeprüfung.  Aufruf im Projektordner:  powershell -ExecutionPolicy Bypass -File tools\test.ps1
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
Set-Location (Split-Path $PSScriptRoot -Parent)
& $g --headless --path . --editor --quit | Out-Null          # Klassen-Cache auffrischen
& $g --headless --path . -s res://tests/check_load.gd
& $g --headless --path . -s res://tests/run_tests.gd 2>&1 | Select-String -Pattern "FAIL|SCRIPT ERROR|ERGEBNIS"
