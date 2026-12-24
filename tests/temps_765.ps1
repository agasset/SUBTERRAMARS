# Genera el resum dels recorreguts i dels intents descartats a partir dels passos de joc.
$ErrorActionPreference='Stop'
$names='Daniel Morgan','Elena Vidal','Kenji Nakamura','Amara Okafor','Gabriel Costa','Maya Laurent'
$root='docs/temps_765'
New-Item -ItemType Directory -Force $root | Out-Null
$previous=(Get-Content 'docs/orde_761/dades.js' -Raw) -replace '^const data=',''|ConvertFrom-Json
$results=foreach($i in 1..6){
  $folder="tmp/b765/CREW_0$i"
  $campaigns=@(Get-ChildItem "$folder/*.json"|Sort-Object LastWriteTime)
  $last=$campaigns[-1]
  $r=Get-Content $last -Raw|ConvertFrom-Json
  $events=$r.history
  $end=$events[-1]
  if($end.seed -ne $previous[$i-1][-1].seed){throw "Llavor $i"}
  $total=0
  foreach($log in Get-ChildItem "$folder/*.jsonl"){
    $a=Get-Content $log -First 1|ConvertFrom-Json
    $b=Get-Content $log -Tail 1|ConvertFrom-Json
    if($a -and $b){$total+=$b.t-$a.t+1}
  }
  $times=@{}
  $prev=0
  foreach($event in $events){
    $depth=[int]$event.d
    $times[$depth]+=([int]$event.t-$prev)
    $prev=[int]$event.t
  }
  $cum=0
  $floors=foreach($d in 1..$end.d){
    $rows=@($events|Where-Object d -eq $d)
    if(!$rows.Count){continue}
    $v=$rows[-1];$cum+=$times[$d]
    $pick=$rows|Where-Object label -eq 'Recuperada'|Select-Object -First 1
    [PSCustomObject]@{Estrat=-$d;Sales=$v.rooms;Flora=$v.flora;Fauna=$v.fauna;Vetes=$v.veins;SalaReliquia=$pick.room;Segons=[Math]::Round(($times[$d]*.06));Acumulat=[Math]::Round($cum*.06)}
  }
  if($r.ok -and ($end.relics -ne 20 -or $end.d -ne 20 -or $end.label -ne 'Final' -or ($events|Where-Object label -eq 'Recuperada').Count -ne 20)){throw "Registre incomplet $i"}
  $floors|Export-Csv "$root/CREW_0$i.csv" -Delimiter ';' -Encoding utf8BOM
  [PSCustomObject]@{Astronauta=$names[$i-1];Llavor=$end.seed;Completada=$r.ok;Reliquies=$end.relics;Anterior=[Math]::Round($previous[$i-1][-1].t*.06);Segons=[Math]::Round($end.t*.06);AmbIntents=[Math]::Round($total*.06);Sales=($floors|Measure-Object Sales -Sum).Sum;Flora=($floors|Measure-Object Flora -Sum).Sum;Fauna=($floors|Measure-Object Fauna -Sum).Sum;Vetes=($floors|Measure-Object Vetes -Sum).Sum;Travesses=$end.trips;Trets=$end.shots;Despreniments=$end.falls;Registre=$last.BaseName}
}
$results|Export-Csv "$root/resum.csv" -Delimiter ';' -Encoding utf8BOM
'const runs='+($results|ConvertTo-Json -Compress)|Set-Content "$root/temps.js"
$results|Format-Table Astronauta,Reliquies,Segons,AmbIntents,Sales,Flora,Fauna,Vetes,Registre
