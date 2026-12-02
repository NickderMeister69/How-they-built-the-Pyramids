# Windows-EXE bauen (braucht die Godot-Exportvorlagen 4.7.2). Ergebnis: PyramidCoop.exe im Hauptordner
# (per .gitignore vom Commit ausgenommen) und eine Kopie in build\windows\.
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
Set-Location (Split-Path $PSScriptRoot -Parent)
& $g --headless --path . --export-release "Windows Desktop" PyramidCoop.exe
New-Item -ItemType Directory -Force build\windows | Out-Null
Copy-Item PyramidCoop.exe build\windows\PyramidCoop.exe -Force
Get-FileHash PyramidCoop.exe -Algorithm MD5
