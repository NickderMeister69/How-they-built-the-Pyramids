# Standbilder und Kontaktbögen aus den Referenzvideos (für den Agenten video-auswertung).
# Ein einfacher Aufruf statt cd/Variablen/Schleifen, damit keine Rückfragen kommen.
#
# Einzelbilder (Zeiten als h:mm:ss, m:ss oder Sekunden):
#   .\tools\frames.ps1 -Video vI -Out preise -Times 0:02:02+0:11:20+1932
# Kontaktbogen (5x4 Bilder ab Start im Abstand Step Sekunden):
#   .\tools\frames.ps1 -Video v5 -Out preise -Sheet 1:19:30 -Step 2
# Kürzel: v5, v2, v3, vG, vS, vI, vT, vR. Bilder landen in build\video_frames\<Out>\.
param(
	[Parameter(Mandatory = $true)][string]$Video,
	[Parameter(Mandatory = $true)][string]$Out,
	[string[]]$Times = @(),
	[string]$Sheet = "",
	[double]$Step = 2
)
$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
$ids = @{ v5 = "g4vUBZ2sdNc"; v2 = "HMlOe4Uk3bA"; v3 = "VYJcqSnMb9o"; vG = "GVfMKFmRMow"; vS = "s9tnORyvLQc"; vI = "_IeH21HMqcY"; vT = "t7KuT3rcpVM"; vR = "omEkdug88l0" }
if (-not $ids.ContainsKey($Video)) { throw "Unbekanntes Kürzel '$Video'. Erlaubt: $($ids.Keys -join ', ')" }
$file = Get-ChildItem -LiteralPath (Join-Path $root "Videos") -File | Where-Object { $_.Name -like "*$($ids[$Video])*" } | Select-Object -First 1
if (-not $file) { throw "Video $Video nicht gefunden." }

$ffmpeg = (Get-Command ffmpeg -ErrorAction SilentlyContinue).Source
if (-not $ffmpeg) { $ffmpeg = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\Gyan.FFmpeg_Microsoft.Winget.Source_8wekyb3d8bbwe\ffmpeg-9.1-full_build\bin\ffmpeg.exe" }

$dir = Join-Path $root "build\video_frames\$Out"
New-Item -ItemType Directory -Force -Path $dir | Out-Null

function Get-Seconds([string]$t) {
	$p = $t.Split(":") | ForEach-Object { [double]$_ }
	$s = 0.0
	foreach ($x in $p) { $s = $s * 60 + $x }
	return $s
}
function Get-Label([double]$s) {
	$h = [int][math]::Floor($s / 3600); $m = [int][math]::Floor(($s % 3600) / 60); $r = [int][math]::Floor($s % 60)
	return "{0}_{1:00}_{2:00}" -f $h, $m, $r
}

# Zeiten dürfen auch mit + getrennt sein (1:35:14+1:42:32): Kommas machen in PowerShell
# eine Liste daraus, und solche Aufrufe fragt Claude Code beim Agenten trotz Freigabe nach.
$Times = @($Times | ForEach-Object { $_.Split("+") } | Where-Object { $_ -ne "" })
foreach ($t in $Times) {
	$s = Get-Seconds $t
	$target = Join-Path $dir ("{0}_{1}.png" -f $Video, (Get-Label $s))
	& $ffmpeg -loglevel error -ss $s -i $file.FullName -frames:v 1 -y $target
	Write-Output $target
}
if ($Sheet -ne "") {
	$s = Get-Seconds $Sheet
	$target = Join-Path $dir ("{0}_sheet_{1}_step{2}.jpg" -f $Video, (Get-Label $s), $Step)
	& $ffmpeg -loglevel error -ss $s -i $file.FullName -vf "fps=1/$Step,scale=384:-1,tile=5x4" -frames:v 1 -q:v 4 -y $target
	Write-Output $target
}
