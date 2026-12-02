# Screenshot zur Sichtprüfung. Beispiel:
#   powershell -ExecutionPolicy Bypass -File tools\shot.ps1 kai --host shot_kai --trader 1 --fly 1 --cam 33,6,-86,-33,-18
# Weitere Schalter in tests\Screenshot.gd (--demo N, --spawn typ1,typ2, --menu name, --settings Reiter, --ending 1, --packup 1, ...).
param([Parameter(Mandatory)][string]$Name, [Parameter(ValueFromRemainingArguments)][string[]]$Rest)
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
Set-Location (Split-Path $PSScriptRoot -Parent)
New-Item -ItemType Directory -Force build\shots | Out-Null
$out = (Resolve-Path build\shots).Path + "\$Name.png"
& $g --path . --resolution 1600x900 -- @Rest --shot $out
"Gespeichert: $out"
