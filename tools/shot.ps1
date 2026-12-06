# Screenshot zur Sichtprüfung. Beispiel:
#   .\tools\shot.ps1 kai --host shot_kai --trader 1 --fly 1 --cam 33,6,-86,-33,-18
# Weitere Schalter in tests\Screenshot.gd (--demo N, --spawn typ1,typ2, --menu name, --settings Reiter, --ending 1, --packup 1, ...).
# 0.9.77: Werte mit Kommas dürfen ohne Anführungszeichen stehen (PowerShell macht daraus eine Liste, hier wieder zusammengesetzt);
# bleibt das Spiel hängen (z. B. Skriptfehler), wird es nach $TimeoutS Sekunden beendet – es bleibt nie ein Fenster offen.
param([Parameter(Mandatory)][string]$Name, [Parameter(ValueFromRemainingArguments)][object[]]$Rest)
. "$PSScriptRoot\godot.ps1"
$g = Get-Godot
$TimeoutS = 120
Set-Location (Split-Path $PSScriptRoot -Parent)
New-Item -ItemType Directory -Force build\shots | Out-Null
$out = (Resolve-Path build\shots).Path + "\$Name.png"
$argv = @("--path", ".", "--resolution", "1600x900", "--")
foreach ($a in $Rest) {
    if ($a -is [array]) { $argv += ($a -join ",") } else { $argv += [string]$a }
}
$argv += @("--shot", $out)
# Direkter Aufruf im Job (Start-Process scheitert am Godot-Konsolenstarter mit Fehler 193, sobald Pfade Leerzeichen haben)
$start = Get-Date
$job = Start-Job -ScriptBlock { param($exe, $a, $wd) Set-Location $wd; & $exe @a 2>&1 } -ArgumentList $g, $argv, (Get-Location).Path
$done = Wait-Job $job -Timeout $TimeoutS
Receive-Job $job
if (-not $done) {
    # nur Godot-Prozesse beenden, die dieser Aufruf gestartet hat
    Get-Process Godot* -ErrorAction SilentlyContinue | Where-Object { $_.StartTime -ge $start } | Stop-Process -Force
    Remove-Job $job -Force
    "FEHLER: Spiel nach $TimeoutS s ohne Screenshot beendet (Skriptfehler? Ausgabe oben)."
    exit 1
}
Remove-Job $job
if (Test-Path $out) { "Gespeichert: $out" } else { "FEHLER: kein Bild erzeugt"; exit 1 }
