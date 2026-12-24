param([int]$Crew,[int]$Seed)
$dir="$PWD\tmp\b766\CREW_0$Crew"
New-Item -ItemType Directory -Force $dir|Out-Null
$env:APPDATA=$dir
$env:LOCALAPPDATA=$dir
$godot="C:\projectes\CREAR VIDEOJOCS\Godot_v4.8-stable_win64_console.exe"
do {
  & $godot --path . --headless --audio-driver Dummy --script tests/player_766.gd --quit-after 500000 -- player $Seed $Crew continuous roster reserve biomes757 blind765 finish_kit cells *>> "$dir/campaign.log"
  $status=$LASTEXITCODE
} while ($status -eq 12)
Get-Content "$dir/campaign.log" -Tail 3
exit $status
