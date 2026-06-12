param(
    [ValidateSet('Status', 'Next', 'RunOnce')]
    [string]$Mode = 'Status',

    [string]$Workspace = (Get-Location).Path,

    [string]$GoalFile = '',

    [string]$LoopJson = '',

    [string]$LoopFile = '',

    [int]$MaxIterations = 1,

    [switch]$AllowRiskyChanges,

    [switch]$ForceFallbackSecretScan,

    [string]$Command = ''
)

$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $PSCommandPath
. (Join-Path $scriptRoot 'LayeredLoop.Common.ps1')

function Invoke-StopGuard {
    param(
        [string]$Root,
        [string]$JsonPath,
        [string]$MarkdownPath,
        [switch]$AllowRisky,
        [switch]$ForceFallbackSecret
    )

    $guardPath = Join-Path $scriptRoot 'Invoke-LayeredLoopGuard.ps1'
    if (-not (Test-Path -LiteralPath $guardPath)) {
        return [PSCustomObject]@{
            exitCode = 127
            status = 'FAIL'
            output = $null
            raw = 'guard script missing'
        }
    }

    $arguments = @(
        '-NoProfile',
        '-ExecutionPolicy',
        'Bypass',
        '-File',
        $guardPath,
        '-Mode',
        'Stop',
        '-Workspace',
        $Root,
        '-LoopJson',
        $JsonPath,
        '-LoopFile',
        $MarkdownPath
    )

    if ($AllowRisky) {
        $arguments += '-AllowRiskyChanges'
    }
    if ($ForceFallbackSecret) {
        $arguments += '-ForceFallbackSecretScan'
    }

    $guardOutput = & powershell @arguments 2>&1
    $exitCode = $LASTEXITCODE
    $text = ($guardOutput | Out-String).Trim()
    $parsed = $null
    try {
        if (-not [string]::IsNullOrWhiteSpace($text)) {
            $parsed = $text | ConvertFrom-Json
        }
    }
    catch {
        $parsed = $null
    }

    return [PSCustomObject]@{
        exitCode = $exitCode
        status = if ($null -ne $parsed) { $parsed.status } else { 'FAIL' }
        output = $parsed
        raw = if ($null -eq $parsed) { $text } else { $null }
    }
}

$issues = [System.Collections.Generic.List[object]]::new()
$resolvedWorkspace = (Resolve-Path -LiteralPath $Workspace).Path
$resolvedGoalFile = Resolve-LayeredLoopPath -Root $resolvedWorkspace -PathValue $GoalFile -DefaultName 'goal.md'
$resolvedLoopJson = Resolve-LayeredLoopPath -Root $resolvedWorkspace -PathValue $LoopJson -DefaultName 'loop.json'
$resolvedLoopFile = Resolve-LayeredLoopPath -Root $resolvedWorkspace -PathValue $LoopFile -DefaultName 'loop.md'

Test-LayeredLoopProtectedText -Issues $issues -Text $Command -EvidenceLabel 'command'

$goalText = ''
if (Test-Path -LiteralPath $resolvedGoalFile) {
    $goalText = Get-Content -LiteralPath $resolvedGoalFile -Encoding UTF8 -Raw
    Test-LayeredLoopProtectedText -Issues $issues -Text $goalText -EvidenceLabel 'goal file'
}

$decision = Get-LayeredLoopStateDecision -LoopJsonPath $resolvedLoopJson -LoopMdPath $resolvedLoopFile -Issues $issues
$guardResult = $null

if (@($issues | Where-Object { $_.severity -eq 'BLOCKED' }).Count -gt 0) {
    $decision = [PSCustomObject]@{
        status = 'BLOCKED'
        nextLayer = $decision.nextLayer
        reason = 'protected-boundary'
        requiredInput = 'explicit user authority required'
    }
}

if ($Mode -eq 'RunOnce') {
    $guardResult = Invoke-StopGuard -Root $resolvedWorkspace -JsonPath $resolvedLoopJson -MarkdownPath $resolvedLoopFile -AllowRisky:$AllowRiskyChanges -ForceFallbackSecret:$ForceFallbackSecretScan
    if ($guardResult.status -eq 'BLOCKED') {
        $decision.status = 'BLOCKED'
        $decision.reason = 'stop-guard-blocked'
        $decision.requiredInput = 'resolve guard BLOCKED issue'
    }
    elseif ($guardResult.status -ne 'PASS' -and $decision.status -ne 'BLOCKED') {
        $decision.status = 'FAIL'
        $decision.reason = 'stop-guard-fail'
        if ([string]::IsNullOrWhiteSpace([string]$decision.nextLayer)) {
            $decision.nextLayer = 'layer-loop-manifest'
        }
        $decision.requiredInput = 'repair loop.json, loop.md, or evidence artifacts until Stop Guard PASS'
    }
}

$blockedCount = @($issues | Where-Object { $_.severity -eq 'BLOCKED' }).Count
$failCount = if ($decision.status -eq 'FAIL') { 1 } else { 0 }

$result = [PSCustomObject]@{
    mode = $Mode
    workspace = $resolvedWorkspace
    goalFile = $resolvedGoalFile
    loopJson = $resolvedLoopJson
    loopFile = $resolvedLoopFile
    status = $decision.status
    nextLayer = $decision.nextLayer
    reason = $decision.reason
    requiredInput = $decision.requiredInput
    blocked = ($decision.status -eq 'BLOCKED')
    blockedCount = $blockedCount
    failCount = $failCount
    maxIterations = $MaxIterations
    executedLayer = $false
    executor = 'state-and-guard-only'
    guard = $guardResult
    issues = $issues
}

$result | ConvertTo-Json -Depth 10

if ($result.status -eq 'BLOCKED') {
    exit 2
}

if ($Mode -eq 'RunOnce' -and $result.status -ne 'PASS') {
    exit 2
}

exit 0
