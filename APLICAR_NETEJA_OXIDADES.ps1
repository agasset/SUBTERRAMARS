$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
if (-not (Test-Path -LiteralPath (Join-Path $root 'project.godot'))) { throw 'No es troba project.godot. Extreu el ZIP sobre la carpeta pare del projecte SubterraMars.' }
$list = Join-Path $root 'docs\OXIDADES_ELIMINAR.txt'
$paths = Get-Content -LiteralPath $list -Encoding UTF8
if (@($paths).Count -ne 165) { throw 'La llista de neteja no es valida.' }
$deleted = 0
foreach ($rel in $paths) {
    if ($rel -notmatch '^assets/[^:]+\.png$' -or $rel.Contains('..')) { throw "Ruta no valida: $rel" }
    $path = Join-Path $root ($rel.Replace('/', '\'))
    if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path -Force; $deleted++ }
    if (Test-Path -LiteralPath ($path + '.import') -PathType Leaf) { Remove-Item -LiteralPath ($path + '.import') -Force }
}
Write-Host "Neteja completada: $deleted PNG eliminats; els altres ja no existien."
Write-Host 'Obre Godot i deixa que importi els recursos nous. F2 obre la prova procedural.'
