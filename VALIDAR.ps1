param([switch]$Live)
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot
$tools = "$env:LOCALAPPDATA\TheWildlands"
$env:Path = "$tools\luau;$tools\python;$tools\Rojo-7.5.1;$env:Path"
function Invoke-Checked {
    $arguments = @($args | Select-Object -Skip 1)
    & $args[0] @arguments
    if ($LASTEXITCODE) { throw "Error $LASTEXITCODE en $($args[0])" }
}
$tests = (Get-ChildItem tests/*.luau).FullName
$shared = (Get-ChildItem src/shared/*.luau).FullName
$sources = (Get-ChildItem src/*/*.luau).FullName
Invoke-Checked luau-analyze @shared @tests
Invoke-Checked luau-compile @sources > $null
foreach ($test in $tests) { Invoke-Checked luau $test }
foreach ($place in 'lobby','survival') { Invoke-Checked rojo build "$place.project.json" -o "$place.rbxlx" }
Invoke-Checked python -X utf8 tests/place.py
if ($Live) { Invoke-Checked python -X utf8 tests/live.py }
