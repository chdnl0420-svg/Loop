param(
    [ValidateSet('Status', 'Stop', 'PreToolUse')]
    [string]$Mode = 'Status',

    [string]$Workspace = (Get-Location).Path,

    [string]$Command = '',

    [string]$LoopJson = '',

    [string]$LoopFile = '',

    [switch]$AllowRiskyChanges,

    [switch]$ForceFallbackSecretScan
)

$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $PSCommandPath
. (Join-Path $scriptRoot 'LayeredLoop.Common.ps1')

$issues = [System.Collections.Generic.List[object]]::new()
$resolvedWorkspace = (Resolve-Path -LiteralPath $Workspace).Path
$resolvedLoopJson = Resolve-LayeredLoopPath -Root $resolvedWorkspace -PathValue $LoopJson -DefaultName 'loop.json'
$resolvedLoopFile = Resolve-LayeredLoopPath -Root $resolvedWorkspace -PathValue $LoopFile -DefaultName 'loop.md'

Test-LayeredLoopProtectedText -Issues $issues -Text $Command -EvidenceLabel 'command'

$state = $null
$stateSource = 'markdown-fallback'
if (Test-Path -LiteralPath $resolvedLoopJson) {
    $stateSource = 'loop-json'
    $state = Get-LayeredLoopJson -Path $resolvedLoopJson -Issues $issues -MissingIsFail
    Test-LayeredLoopJsonSchema -State $state -Issues $issues -StatePath $resolvedLoopJson
}
elseif ($Mode -eq 'Stop') {
    Add-LayeredLoopIssue $issues 'FAIL' 'missing-loop-json' 'Stop mode requires loop.json for v2 state validation' $resolvedLoopJson
}
elseif ($Mode -eq 'Status') {
    Add-LayeredLoopIssue $issues 'WARNING' 'missing-loop-json' 'loop.json is absent; Status mode will use Markdown fallback evidence' $resolvedLoopJson
}

if ($Mode -in @('Status', 'Stop')) {
    Test-LayeredLoopMarkdownEvidence -Issues $issues -Root $resolvedWorkspace -RequireComplete:($Mode -eq 'Stop')
}

if ($Mode -eq 'Stop' -and $null -ne $state) {
    Test-LayeredLoopStateCompleteness -State $state -Issues $issues -StatePath $resolvedLoopJson
}

if ($Mode -eq 'PreToolUse' -and $null -ne $state -and [string](Get-LayeredLoopProperty $state 'status') -eq 'PASS') {
    Test-LayeredLoopStateCompleteness -State $state -Issues $issues -StatePath $resolvedLoopJson
}

if ($Mode -in @('Stop', 'PreToolUse') -and -not $AllowRiskyChanges) {
    Test-LayeredLoopDiffSafety -Issues $issues -Root $resolvedWorkspace
}

$ownership = $null
$secretScan = $null
if ($Mode -eq 'Stop' -or ($Mode -eq 'PreToolUse' -and $null -ne $state -and [string](Get-LayeredLoopProperty $state 'status') -eq 'PASS')) {
    $ownership = Test-LayeredLoopOwnership -Issues $issues -Root $resolvedWorkspace
    $secretScan = Invoke-LayeredLoopSecretScan -Issues $issues -Root $resolvedWorkspace -ForceFallback:$ForceFallbackSecretScan
}

$status = Get-LayeredLoopStatusFromIssues -Issues $issues
$blockedCount = @($issues | Where-Object { $_.severity -eq 'BLOCKED' }).Count
$failCount = @($issues | Where-Object { $_.severity -eq 'FAIL' }).Count
$warningCount = @($issues | Where-Object { $_.severity -eq 'WARNING' }).Count

$result = [PSCustomObject]@{
    mode = $Mode
    workspace = $resolvedWorkspace
    loopJson = $resolvedLoopJson
    loopFile = $resolvedLoopFile
    stateSource = $stateSource
    status = $status
    blockedCount = $blockedCount
    failCount = $failCount
    warningCount = $warningCount
    ownership = $ownership
    secretScan = $secretScan
    issues = $issues
}

$result | ConvertTo-Json -Depth 10

if ($Mode -in @('Stop', 'PreToolUse') -and $status -ne 'PASS') {
    exit 2
}

exit 0
