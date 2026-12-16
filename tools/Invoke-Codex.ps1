[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateNotNullOrEmpty()][string]$Task,
    [switch]$Edit
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$cli = Get-ChildItem "$HOME\.antigravity-ide\extensions\openai.chatgpt-*\bin\windows-*\codex.exe" -File -ErrorAction SilentlyContinue |
    Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
if (-not $cli) {
    $cli = (Get-Command codex.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
}
if (-not $cli) { throw 'Codex CLI no encontrado. Comprueba la extension de OpenAI o el PATH.' }

$sandbox = if ($Edit) { 'workspace-write' } else { 'read-only' }
$scope = if ($Edit) { 'Edita solo las rutas asignadas en la tarea.' } else { 'Solo analiza. No modifiques archivos.' }
$prompt = @"
Eres Codex en THE WILDLANDS. Gemini coordina. Respeta AGENTS.md y los cambios previos.
$scope No delegues ni invoques otras IA. No publiques, hagas commits ni accedas a secretos.
Responde en castellano de forma breve con resultado, archivos, pruebas y pendientes aplicables.
Tarea del coordinador
$Task
"@
$previousEncoding = $OutputEncoding
try {
    $OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $prompt | & $cli exec --ephemeral --color never --sandbox $sandbox -C $root -
    $code = $LASTEXITCODE
} finally {
    $OutputEncoding = $previousEncoding
}
exit $code
