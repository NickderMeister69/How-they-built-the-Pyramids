# Spielerdoku (docs/BAUPLAENE.md, MASCHINEN.md, MONUMENTE.md, SHABTI.md, STEUERUNG.md) aus den Spieldaten erzeugen.
# Aufruf im Projektordner:  powershell -ExecutionPolicy Bypass -File tools\docs.ps1
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
Set-Location (Split-Path $PSScriptRoot -Parent)
& $g --headless --path . --editor --quit | Out-Null          # Klassen-Cache auffrischen
& $g --headless --path . -s res://tools/docs_gen.gd
