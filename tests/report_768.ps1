$ErrorActionPreference='Stop'
$root='docs/perfil_768'
$run=Get-Content "$root/verificacio.json" -Raw|ConvertFrom-Json
$previous=Get-Content docs/perfil_767/verificacio.json -Raw|ConvertFrom-Json
$log=Get-Content tmp/b768/campaign.log
$events=Get-Content tmp/b768/events.jsonl |ForEach-Object {$_|ConvertFrom-Json}
if(!$run.finished -or !$run.returned_to_diary -or $run.campaigns.Count -ne 6 -or $run.secret_replay.Count -ne 15){throw 'Diari incomplet'}
function Format-Durada([int]$seconds){
  $s=[Math]::Abs($seconds)
  $prefix=if($seconds -lt 0){'−'}else{''}
  $prefix+('{0:00}:{1:00}:{2:00}' -f [Math]::Floor($s/3600),[Math]::Floor(($s%3600)/60),($s%60))
}
$details=foreach($p in $run.campaigns){
  $id=$p.crew
  $n=[int]$id.Substring(5)
  $prior=$previous.campaigns|Where-Object crew -eq $id
  $lines=@($events|Where-Object crew -eq $id)
  $last=$p.runs[-1]
  $picked=@($lines|Where-Object { $_.seed -eq $last.seed -and $_.label -eq 'Recuperada' }|Select-Object -ExpandProperty d -Unique)
  if($picked.Count -ne 20 -or $last.result -ne 'Completada' -or @($lines|Where-Object label -eq 'Mort').Count -ne $p.deaths){throw "Registre incomplet de $id"}
  foreach($attempt in $p.runs){
    if($attempt.result -eq 'Mort' -and !($log -match "^DEATH RESTORED $($attempt.seed) ")){throw "Falta la comprovació al disc de $id"}
  }
  $secret=$n -eq 6
  $entries=$n+[int]$secret
  $diary="DIARY $id entries=$entries secret="+$secret.ToString().ToLowerInvariant()
  if($log -notcontains $diary){throw "Falta $diary"}
  $seq=@($log|Where-Object { $_.StartsWith("SEQUENCE $id ") })
  if($seq.Count -ne 1 -or [regex]::Matches($seq[0],'"personal\d+"').Count -ne 21 -or [regex]::Matches($seq[0],'"secret\d+"').Count -ne (15*[int]$secret)){throw "Seqüència pendent de $id"}
  if($n -gt 1 -and !($log -match "^INHERITED $id ")){throw "Equip pendent de $id"}
  [pscustomobject]@{Astronauta=$p.name;TempsAnterior=(Format-Durada $prior.seconds);TempsActual=(Format-Durada $p.seconds);Diferència=(Format-Durada ($p.seconds-$prior.seconds));MortsAbans=$prior.deaths;MortsAra=$p.deaths;Expedicions=$p.runs.Count;IntentGuanyador=(Format-Durada $last.seconds);Relíquies=$picked.Count;Parelles=$p.pairs}
}
$details|Export-Csv "$root/campanyes.csv" -Encoding utf8BOM -Delimiter ';'
$details|Format-Table
$log|Where-Object {$_ -match '^(SWITCH |INHERITED |DEAD ON DISK |DEATH RESTORED |NEW CAVES |BEGIN CREW|END CREW|SEQUENCE |DIARY |VICTORY )'}|Set-Content "$root/registre.txt" -Encoding utf8
$before=($previous.campaigns|Measure-Object -Property seconds -Sum).Sum
$now=($run.campaigns|Measure-Object -Property seconds -Sum).Sum
$deaths=($run.campaigns|Measure-Object -Property deaths -Sum).Sum
$delta=[Math]::Round(100*($now-$before)/$before,1)
"Total $(Format-Durada $now) · $deaths morts · $delta %"
$table=$details|Select-Object Astronauta,TempsAnterior,TempsActual,Diferència,MortsAbans,MortsAra,IntentGuanyador|ConvertTo-Html -Fragment
$levels=foreach($line in $log){
 if($line -match '^INHERITED CREW_0(\d) (.+) modifiers=(\d+) biological=(\d+)'){
    $equipment=$Matches[2]|ConvertFrom-Json
    [pscustomobject]@{Astronauta=$run.campaigns[[int]$Matches[1]-1].name;Eina=$equipment.mining;Vestit=$equipment.suit;Botes=$equipment.boots;Casc=$equipment.helmet_light;Escàner=$equipment.bio_scanner;Motxilla=$equipment.backpack;Dron=$equipment.supply_drone;Projector=$equipment.weapon;Escut=$equipment.shield;Modificadors=$Matches[3];Espècies=$Matches[4]}
 }
}
$equip=$levels|ConvertTo-Html -Fragment
@"
<!doctype html><html lang="ca"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>SUBTERRA · Recerca compartida</title>
<style>body{background:#07121b;color:#eff8ff;font:16px/1.5 system-ui;margin:4vw auto;max-width:1180px;padding:0 20px}a,b{color:#69e3ea}header,th{color:#ffc579}article{margin:22px 0;padding:16px;background:#102633;border-radius:10px;overflow:auto}table{border-collapse:collapse;width:100%;text-align:right;font-variant-numeric:tabular-nums}th,td{padding:9px;border-bottom:1px solid #335361}td:first-child,th:first-child{text-align:left;white-space:nowrap}p{max-width:85ch}img{width:100%;max-width:800px}</style>
<header>SUBTERRA · MARS / OXIDAT 768</header>
<h1>Recerca i equipament compartits</h1>
<p><b>$(Format-Durada $now) de joc actiu · $deaths morts · 6 victòries</b></p>
<p>Temps acumulat en hores, minuts i segons, inclosos els intents acabats en mort. La prova anterior va durar $(Format-Durada $before). El primer astronauta comença de zero en totes dues proves. Les coves aleatòries i els canvis en les decisions de l’explorador també afecten el resultat.</p>
<article>$table</article>
<h2>Nivells en començar cada nova missió</h2>
<p>Mostra dels nivells i registres que ha rebut cada astronauta. El magatzem, les relíquies, les coves i els consumibles es gestionen per separat.</p>
<article>$equip</article>
<h2>Diari després de tornar a obrir el perfil</h2><a href="diari_6.jpg"><img src="diari_6_petita.jpg" alt="Els set finals al diari"></a>
<p><a href="campanyes.csv">Campanyes</a> · <a href="registre.txt">Canvis de tripulació i morts</a> · <a href="verificacio.json">Verificació del desament</a></p></html>
"@|Set-Content "$root/index.html" -Encoding utf8
