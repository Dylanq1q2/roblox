[CmdletBinding(DefaultParameterSetName = 'Verificar')]
param(
    [Parameter(Mandatory, ParameterSetName = 'Generar')][ValidateRange(1,9007199254740991)][long]$Universo,
    [Parameter(Mandatory, ParameterSetName = 'Generar')][ValidateRange(1,9007199254740991)][long]$Puerto,
    [Parameter(Mandatory, ParameterSetName = 'Generar')][ValidateRange(1,9007199254740991)][long]$Isla,
    [Parameter(ParameterSetName = 'Verificar')][switch]$Verificar
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$tools = Join-Path $env:LOCALAPPDATA 'TheWildlands'
$env:Path = "$tools\python;$tools\Rojo-7.5.1;$env:Path"
$arguments = @('--verificar')
if ($PSCmdlet.ParameterSetName -eq 'Generar') {
    if ($Puerto -eq $Isla) { throw 'Puerto e isla deben ser lugares diferentes.' }
    $arguments = @('--ids', $Universo, $Puerto, $Isla)
}
& python -X utf8 (Join-Path $PSScriptRoot 'prepare_beta.py') @arguments
if ($LASTEXITCODE) { throw 'No se pudo preparar la beta.' }
