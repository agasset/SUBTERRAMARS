param([switch]$Inheritance)
$dir=if($Inheritance){"$PWD\tmp\b768"}else{"$PWD\tmp\b767"}
$extra=if($Inheritance){"inherit768"}else{"standard"}
New-Item -ItemType Directory -Force $dir|Out-Null
$env:APPDATA=$dir
$env:LOCALAPPDATA=$dir
$godot="C:\projectes\CREAR VIDEOJOCS\Godot_v4.8-stable_win64_console.exe"
do {
  & $godot --path . --headless --audio-driver Dummy --script tests/shared_767.gd --quit-after 500000 -- player 314159 1 continuous roster reserve biomes757 blind765 finish_kit cells shared767 $extra *>> "$dir/campaign.log"
  $status=$LASTEXITCODE
} while ($status -in 12,13)
Get-Content "$dir/campaign.log" -Tail 4
exit $status
