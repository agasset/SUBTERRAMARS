param(
 [Parameter(Mandatory=$true)]
 [ValidateSet('Codi','Recursos','Compartits','Oxidades','Jardins','Glacials','Cristallines','Geotermiques','Biologiques','Llindar','Nucli','Proves','Boques','Projecte','Inici')]
 [string]$Bloc,
 [ValidateRange(8,450)][int]$MiB=40
)
$ErrorActionPreference='Stop'
Set-StrictMode -Version Latest
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.IO.Compression
$root=Split-Path -Parent $PSScriptRoot
if(!(Test-Path -LiteralPath "$root\project.godot")){throw 'Falta project.godot'}
$dir=Join-Path $root ("tmp\Per_al_xat\{0}_{1}_{2}" -f $Bloc,(Get-Date -Format yyyyMMdd_HHmmss_fff),$PID)
New-Item -ItemType Directory -Path $dir | Out-Null
$profiles=@{1='Oxidades';4='Cristallines';7='Glacials';10='Jardins';13='Geotermiques';16='Biologiques';19='Llindar';20='Nucli'}
function Get-AssetBloc([string]$path){
 if($path -match '^assets/(?:bases_\d+|lifts_\d+)/(\d+)\.'){return $profiles[[int]$Matches[1]]}
 switch -Regex ($path){
  '[/_](oxidized|oxidizedtest|oxidades|oxide)([/_.]|$)' {return 'Oxidades'}
  '[/_](gardens|jardins)([/_.]|$)' {return 'Jardins'}
  '[/_](glacial|glacials)([/_.]|$)' {return 'Glacials'}
  '[/_](crystalline|cristallines)([/_.]|$)' {return 'Cristallines'}
  '[/_](geothermal|geotermiques)([/_.]|$)' {return 'Geotermiques'}
  '[/_](biological|biologiques)([/_.]|$)' {return 'Biologiques'}
  '[/_](threshold|llindar)([/_.]|$)' {return 'Llindar'}
  '[/_](core|nucli)([/_.]|$)' {return 'Nucli'}
  default {return 'Compartits'}
 }
}
$paths=@('TRASPAS_CHAT.md','AGENTS.md')
if($Bloc -in 'Inici','Codi','Projecte'){$paths+=@('project.godot','scripts','scenes','shaders')}
if($Bloc -eq 'Proves'){$paths+='tests'}
if($Bloc -eq 'Boques'){$paths+=@('docs/boques_791','docs/boques_790','docs/boques_785/original.png','docs/boques_785/original_mini.png')}
if($Bloc -eq 'Inici'){
 $paths+=@('tests/boques_785.gd','tests/boques_790.gd','tests/boques_791.cjs','docs/boques_790/comparativa.png','docs/boques_791/resum.jpg','docs/boques_791/resum.html','docs/boques_791/dades.js')
 foreach($seed in '134029','134030'){
  $base="docs/boques_791/$seed"
  $paths+="$base/vistafinal.tsv"
  if(Test-Path "$root/$base"){
   foreach($img in Get-ChildItem "$root/$base" -Filter '*_mini.jpg' -File){$paths+="$base/$($img.Name)"}
  }
 }
}
if($Bloc -notin 'Codi','Proves','Boques','Inici'){$paths+='assets'}
$files=foreach($name in $paths){
 $source=Join-Path $root $name
 if(!(Test-Path -LiteralPath $source)){Write-Warning "No disponible: $name"; continue}
 foreach($file in Get-ChildItem -LiteralPath $source -Recurse -File){
  if($file.Attributes -band [IO.FileAttributes]::ReparsePoint){continue}
  $relative=$file.FullName.Substring($root.Length+1).Replace('\','/')
  if($relative -notmatch '\.(godot|gd|gdshader|gdshaderinc|uid|tscn|tres|res|translation|csv|json|png|jpg|webp|svg|wav|mp3|ogg|ttf|otf|import|tsv|md|html|js|cjs|ps1)$'){continue}
  if($relative -match '(^|/)(\.|tmp/|private/|secrets?/)|(^|/)(credentials|export_presets|passwords)\.'){continue}
  if($name -eq 'assets' -and $Bloc -notin 'Recursos','Projecte' -and (Get-AssetBloc $relative) -ne $Bloc){continue}
  [pscustomobject]@{Path=$relative; File=$file}
 }
}
$part=0
$limit=$MiB*1MB
$zip=$null
$manifest=New-Object 'System.Collections.Generic.List[string]'
try{
 foreach($item in $files){
  $file=$item.File
  $size=$file.Length+1024+4*$item.Path.Length
  if($size -gt $limit){throw "Fitxer massa gran. Augmenta MiB per a $($item.Path)"}
  if(!$zip -or ($used+$size) -gt $limit){
   if($zip){$zip.Dispose()}
   $part++
   $zipName='SubterraMars_{0}_{1:00}.zip' -f $Bloc,$part
   $zip=[IO.Compression.ZipFile]::Open((Join-Path $dir ($zipName+'.partial')),[IO.Compression.ZipArchiveMode]::Create)
   $used=0
  }
  $entry='SubterraMars/'+$item.Path
  try{
   [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip,$file.FullName,$entry,[IO.Compression.CompressionLevel]::Fastest)
  }catch{
   throw "No s'ha pogut llegir $relative. Si el joc esta escrivint resultats, espera que acabi i torna a executar el BAT. No enviis fitxers .partial. $($_.Exception.Message)"
  }
  $manifest.Add("$zipName$([char]9)$($file.Length)$([char]9)$entry")
  $used+=$size
 }
}finally{if($zip){$zip.Dispose()}}
foreach($z in Get-ChildItem -LiteralPath $dir -Filter '*.zip.partial' -File){
 Rename-Item -LiteralPath $z.FullName -NewName $z.BaseName
}
$manifest | Set-Content -LiteralPath "$dir\INDEX.tsv" -Encoding UTF8
Copy-Item -LiteralPath "$root\TRASPAS_CHAT.md" -Destination $dir
Write-Host "Fet. $part ZIP independents, $($manifest.Count) fitxers."
Write-Host $dir
