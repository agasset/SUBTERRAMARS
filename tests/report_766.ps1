$ErrorActionPreference='Stop'
$root='docs/expedicions_766'
$names='Daniel Morgan','Elena Vidal','Kenji Nakamura','Amara Okafor','Gabriel Costa','Maya Laurent'
$rows=foreach($p in (Get-Content "$root/perfils.json" -Raw|ConvertFrom-Json)){
  $name=$names[[int]$p.crew.Substring(5)-1]
  $end=Get-Content "tmp/b766/$($p.crew)/events.jsonl" | Select-String '"label":"Final"' | Select-Object -Last 1
  if(!$end -or !$p.won){throw "Final pendent de verificar per a $name"}
  $seconds=[math]::Round(($end.Line|ConvertFrom-Json).play_seconds)
  $recoveries=@(Get-Content "tmp/b766/$($p.crew)/events.jsonl" | Select-String 'Motxilla recuperada' | ForEach-Object {$_.Line|ConvertFrom-Json})
  foreach($run in $p.runs){
    $matchesFound=@($recoveries|Where-Object seed -eq $run.seed|ForEach-Object {"−$($_.d) · sala $($_.room)"})
    [pscustomobject]@{Astronauta=$name;Sector=$p.sector;Llavor=$run.seed;Estrat=-$run.depth;Resultat=$run.result;Causa=$run.reason;Temps=[TimeSpan]::FromSeconds($run.seconds).ToString('hh\:mm\:ss');Recuperacions=$matchesFound -join ', ';TempsTotal=[TimeSpan]::FromSeconds($seconds).ToString('hh\:mm\:ss');Morts=$p.deaths;Pendents=$p.pending}
  }
}
$rows|Export-Csv "$root/expedicions.csv" -Delimiter ';' -Encoding utf8BOM
$rows|Format-Table Astronauta,Llavor,Estrat,Resultat,Temps,Recuperacions,TempsTotal,Morts,Pendents
