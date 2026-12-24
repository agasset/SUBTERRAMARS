$ErrorActionPreference="Stop"
$root="docs/perfil_767"
$report=Get-Content "$root/verificacio.json" -Raw | ConvertFrom-Json
$log=Get-Content tmp/b767/campaign.log
$replay=Get-Content tmp/b767/diari.log
$events=Get-Content tmp/b767/events.jsonl | ForEach-Object { $_ | ConvertFrom-Json }
if(!$report.finished -or !$report.returned_to_diary -or $report.campaigns.Count -ne 6){throw "Reproducció pendent"}
$summary=foreach($p in $report.campaigns){
  $id=$p.crew
  $n=[int]$id.Substring(5)
  $lines=@($events|Where-Object crew -eq $id)
  $victories=@($lines|Where-Object { $_.outcome -eq 'Completada' -and $_.label -in 'Final','Aturada' })
  $deaths=@($lines|Where-Object label -eq "Mort")
  $last=$p.runs[-1]
  $picked=@($lines|Where-Object { $_.seed -eq $last.seed -and $_.label -eq "Recuperada" }|Select-Object -ExpandProperty d -Unique)
  if($picked.Count -ne 20 -or $victories.Count -ne 1 -or $deaths.Count -ne $p.deaths){throw "Registre incomplet de $id"}
  $secret=($n -eq 6)
  $entries=$n+[int]$secret
  $diary="DIARY $id entries=$entries secret="+$secret.ToString().ToLowerInvariant()
  if($secret){
    if($replay -notcontains 'JOURNAL CREW_06 6 wins / 7 entries' -or $log -notcontains 'BEGIN CREW_06 secret' -or !($log -match '^END CREW_06 personal 210\.')){throw 'Falta el desbloqueig'}
    $main='210 s'
    $extra=$report.secret_replay.Count
  }else{
  if($log -notcontains $diary){throw "Falta $diary"}
  $seq=@($log|Where-Object { $_.StartsWith("SEQUENCE $id ") })
  if($seq.Count -ne 1){throw "Seqüència pendent de $id"}
  $main=[regex]::Matches($seq[0],'"personal\d+"').Count
  $extra=[regex]::Matches($seq[0],'"secret\d+"').Count
  if($main -ne 21 -or $extra -ne 0){throw "Escenes de $id"}
  }
  [pscustomobject]@{Astronauta=$p.name;Expedicions=$p.runs.Count;Morts=$p.deaths;Temps=[TimeSpan]::FromSeconds($p.seconds).ToString('hh\:mm\:ss');Relíquies=$picked.Count;Parelles=$p.pairs;FinalsAlDiari=$entries;EscenesSecretesAlDiari=$extra}
}
$summary|Export-Csv "$root/campanyes.csv" -Encoding utf8BOM -Delimiter ';'
$log |Where-Object {$_ -match '^(SWITCH |DEAD ON DISK |DEATH RESTORED |NEW CAVES |BEGIN CREW|END CREW|SEQUENCE |DIARY |VICTORY )'}|Set-Content "$root/registre.txt" -Encoding utf8
$summary|Format-Table
$replay|Where-Object {$_ -match '^(SLOT |JOURNAL |REPLAY COMPLETE )'}|Add-Content "$root/registre.txt" -Encoding utf8
$cards=foreach($i in $report.secret_replay){
  $base="secret_{0:D2}" -f [int]$i
  "<a href='$base.jpg'><img loading='lazy' src='${base}_petita.jpg' alt='Escena $($i+1)'>Escena $($i+1) de $($report.secret_replay.Count)</a>"
}
$table=$summary|Select-Object Astronauta,Expedicions,Morts,Temps,Relíquies,Parelles,FinalsAlDiari|ConvertTo-Html -Fragment
@"
<!doctype html><html lang="ca"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>SUBTERRA · Sis astronautes, un sol perfil</title>
<style>
body{background:#07121b;color:#eff8ff;font:16px/1.5 system-ui;margin:4vw auto;max-width:1180px;padding:0 20px}
a,summary,b{color:#69e3ea}a:hover,summary:hover{color:#ffc579}summary{cursor:pointer;font-weight:bold}
header{color:#ffc579;letter-spacing:.13em;font-weight:700}h1{font-size:clamp(28px,4vw,48px);line-height:1.15;margin:12px 0}
section{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(345px,100%),1fr));gap:18px;margin:18px 0}
img{display:block;width:100%;margin-bottom:8px}article,details{margin:26px 0;padding:16px;background:#102633;border-radius:10px;overflow:auto}
table{border-collapse:collapse;width:100%;text-align:right;font-variant-numeric:tabular-nums}th,td{padding:10px;border-bottom:1px solid #335361}th{color:#96cbd5}td:first-child,th:first-child{text-align:left;white-space:nowrap}p{max-width:80ch}
</style>
<header>SUBTERRA · MARS &nbsp; / &nbsp; OXIDAT 767</header>
<h1>Sis astronautes, un sol perfil</h1>
<p>Després de la sisena victòria, el joc ha reproduït el final personal de la Maya i ha iniciat <b>L’Orde de Mart</b>. La prova automàtica s’ha aturat en canviar de cinemàtica. En tornar a obrir el joc, el diari ha permès veure les $($report.secret_replay.Count) escenes senceres i ha reaparegut en acabar.</p>
<section><a href="diari_5.jpg"><img src="diari_5_petita.jpg" alt="Diari amb cinc entrades">Abans · 5 victòries i 5 finals</a>
<a href="diari_6.jpg"><img src="diari_6_petita.jpg" alt="Diari amb set entrades">Després · 6 victòries i 7 finals</a></section>
<article>$table</article>
<p>El temps actiu del joc inclou els intents acabats en mort. La prova automatitzada a Godot ha fet servir la ranura automàtica del mateix perfil i ha reprès cada mort des del disc. Les captures corresponen a la reproducció des del diari, amb el so desactivat.</p>
<details><summary>Veure totes les escenes del final secret · conté espòilers</summary><section>$cards</section></details>
<a href="campanyes.csv">Campanyes</a> · <a href="registre.txt">Registre dels finals i les morts</a> · <a href="verificacio.json">Verificació del perfil</a></html>
"@|Set-Content "$root/index.html" -Encoding utf8
