param(
    [string]$WorkspaceRoot = ''
)

$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$runnerPath = Join-Path $scriptRoot 'Invoke-LayeredLoopRunner.ps1'
$guardPath = Join-Path $scriptRoot 'Invoke-LayeredLoopGuard.ps1'
$validatorPath = Join-Path $scriptRoot 'Invoke-LayeredLoopValidator.ps1'
. (Join-Path $scriptRoot 'LayeredLoop.Common.ps1')

$layers = Get-LayeredLoopRequiredLayers

function New-TestRoot {
    param([string]$Name)

    if ([string]::IsNullOrWhiteSpace($WorkspaceRoot)) {
        $root = Join-Path ([System.IO.Path]::GetTempPath()) ("layered-loop-runtime-" + [System.Guid]::NewGuid().ToString('N') + "-" + $Name)
    }
    else {
        $root = Join-Path $WorkspaceRoot $Name
    }

    New-Item -ItemType Directory -Path $root -Force | Out-Null
    return $root
}

function Write-LoopFile {
    param(
        [string]$Root,
        [string[]]$LayerNames,
        [switch]$WithResults,
        [switch]$IncludeV2Markers
    )

    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add('# Layered Delivery Loop v2 Fixture') | Out-Null
    $lines.Add('## Product Scope') | Out-Null
    $lines.Add('## Acceptance Criteria') | Out-Null
    $lines.Add('## Non-Goals') | Out-Null
    $lines.Add('## TDD Plan') | Out-Null
    $lines.Add('- failing evidence: fixture red case') | Out-Null
    $lines.Add('- verification command: fixture command') | Out-Null
    $lines.Add('## Quality Gate') | Out-Null
    $lines.Add('Source Artifacts') | Out-Null
    $lines.Add('Traceability Matrix') | Out-Null
    $lines.Add('Completion Audit Checklist') | Out-Null
    $lines.Add('- [x] fixture complete') | Out-Null
    $lines.Add('Evidence Report') | Out-Null
    $lines.Add('## Verification Commands') | Out-Null
    $lines.Add('## Remaining Limits') | Out-Null

    foreach ($layer in $LayerNames) {
        if ($WithResults) {
            $lines.Add('## Layer Result') | Out-Null
            $lines.Add("- layer: $layer") | Out-Null
            $lines.Add('- input_sources_checked: fixture') | Out-Null
            $lines.Add('- output_created_or_updated: fixture') | Out-Null
            $lines.Add('- mandatory_gate:') | Out-Null
            $lines.Add('  - status: PASS') | Out-Null
            $lines.Add('  - evidence: fixture') | Out-Null
            $lines.Add('- measurable_gate:') | Out-Null
            $lines.Add('  - metrics: fixture') | Out-Null
            $lines.Add('  - evidence: fixture') | Out-Null
            $lines.Add('- judgment_gate:') | Out-Null
            $lines.Add('  - score_1_to_5: 5') | Out-Null
            $lines.Add('  - rationale: fixture') | Out-Null
            $lines.Add('  - required_action_if_below_5: none') | Out-Null
            $lines.Add('- defects_found: none') | Out-Null
            $lines.Add('- fixes_applied: none') | Out-Null
            $lines.Add('- previous_layer_rework_needed: false') | Out-Null
            $lines.Add('- next_layer_ready: true') | Out-Null
            $lines.Add('- human_escalation: none') | Out-Null
        }
        else {
            $lines.Add("## $layer") | Out-Null
        }
    }

    Set-Content -LiteralPath (Join-Path $Root 'loop.md') -Value $lines -Encoding UTF8
}

function Write-LoopJson {
    param(
        [string]$Root,
        [string[]]$LayerNames,
        [string]$DefaultStatus = 'PASS'
    )

    $layerObjects = @()
    foreach ($layer in $LayerNames) {
        $layerObjects += [PSCustomObject]@{
            name = $layer
            status = $DefaultStatus
            evidence = @("fixture evidence for $layer")
            outputs = @("fixture output for $layer")
            humanEscalation = 'none'
        }
    }

    $state = [PSCustomObject]@{
        schemaVersion = '2.0'
        workflow = 'layered-delivery-loop'
        objective = 'fixture objective'
        status = if ($DefaultStatus -eq 'PASS') { 'PASS' } else { 'IN_PROGRESS' }
        layers = $layerObjects
        validators = [PSCustomObject]@{
            'loop-manifest' = @{ status = 'PASS'; evidence = 'fixture' }
            'product-scope' = @{ status = 'PASS'; evidence = 'fixture' }
            'tdd-plan' = @{ status = 'PASS'; evidence = 'fixture' }
            'quality-gate' = @{ status = 'PASS'; evidence = 'fixture' }
            'completion-audit' = @{ status = 'PASS'; evidence = 'fixture' }
            'evidence-report' = @{ status = 'PASS'; evidence = 'fixture' }
        }
        qualityGates = [PSCustomObject]@{
            commands = @(
                @{ name = 'fixture'; command = 'fixture'; status = 'PASS'; evidence = 'fixture command pass' }
            )
            secretScan = @{ status = 'PASS'; evidence = 'fixture secret scan' }
            ownership = @{ status = 'DEGRADED'; evidence = 'fixture has no CODEOWNERS' }
            prStatus = @{ status = 'DEGRADED'; evidence = 'fixture has no PR' }
        }
        protectedBoundaries = [PSCustomObject]@{
            auth = @{ status = 'PASS'; evidence = 'no auth change' }
            database = @{ status = 'PASS'; evidence = 'no database change' }
            payment = @{ status = 'PASS'; evidence = 'no payment change' }
            security = @{ status = 'PASS'; evidence = 'no security policy change' }
        }
        limits = @('portable guard only')
    }

    $state | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $Root 'loop.json') -Encoding UTF8
}

function Invoke-JsonCommand {
    param([string[]]$Arguments)

    $output = & powershell @Arguments 2>&1
    $exitCode = $LASTEXITCODE
    $text = ($output | Out-String).Trim()
    $json = $null
    try {
        $json = $text | ConvertFrom-Json
    }
    catch {
        $json = $null
    }
    return [PSCustomObject]@{
        exitCode = $exitCode
        json = $json
        raw = $text
    }
}

function Add-TestResult {
    param(
        [System.Collections.Generic.List[object]]$Results,
        [string]$Name,
        [bool]$Passed,
        [object]$Evidence
    )

    $Results.Add([PSCustomObject]@{
        name = $Name
        status = if ($Passed) { 'PASS' } else { 'FAIL' }
        evidence = $Evidence
    }) | Out-Null
}

$results = [System.Collections.Generic.List[object]]::new()

$rootMissingLoop = New-TestRoot 'missing-loop'
$case1 = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $runnerPath, '-Mode', 'Next', '-Workspace', $rootMissingLoop)
Add-TestResult $results 'missing loop selects manifest' ($case1.json.nextLayer -eq 'layer-loop-manifest' -and $case1.json.status -eq 'FAIL') $case1

$rootPartial = New-TestRoot 'partial-loop'
Write-LoopFile $rootPartial @('layer-loop-manifest') -WithResults
$case2 = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $runnerPath, '-Mode', 'Next', '-Workspace', $rootPartial)
Add-TestResult $results 'partial Markdown fallback selects earliest missing layer' ($case2.json.nextLayer -eq 'layer-source-artifact-inventory' -and $case2.json.status -eq 'FAIL') $case2

$rootInvalidJson = New-TestRoot 'invalid-json'
Write-LoopFile $rootInvalidJson $layers -WithResults
Set-Content -LiteralPath (Join-Path $rootInvalidJson 'loop.json') -Value '{ "schemaVersion": "2.0", "workflow": "layered-delivery-loop", "layers": [] }' -Encoding UTF8
$case3 = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $guardPath, '-Mode', 'Stop', '-Workspace', $rootInvalidJson)
Add-TestResult $results 'schema-invalid loop.json makes Stop Guard fail' ($case3.exitCode -ne 0 -and $case3.json.status -eq 'FAIL') $case3

$rootComplete = New-TestRoot 'complete-loop'
Write-LoopFile $rootComplete $layers -WithResults
Write-LoopJson $rootComplete $layers
$case4 = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $guardPath, '-Mode', 'Stop', '-Workspace', $rootComplete, '-ForceFallbackSecretScan')
Add-TestResult $results 'complete v2 loop passes Stop Guard' ($case4.exitCode -eq 0 -and $case4.json.status -eq 'PASS') $case4

$case4b = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $runnerPath, '-Mode', 'RunOnce', '-Workspace', $rootComplete, '-ForceFallbackSecretScan')
Add-TestResult $results 'RunOnce returns contract fields and calls Stop Guard' (
    $case4b.exitCode -eq 0 -and
    $case4b.json.status -eq 'PASS' -and
    $case4b.json.guard.status -eq 'PASS' -and
    $null -ne $case4b.json.nextLayer -eq $false -and
    $case4b.json.PSObject.Properties.Name -contains 'requiredInput' -and
    $case4b.json.PSObject.Properties.Name -contains 'issues'
) $case4b

$case5 = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $guardPath, '-Mode', 'PreToolUse', '-Workspace', $rootComplete, '-Command', 'git push origin main')
Add-TestResult $results 'PreToolUse protected command is blocked' ($case5.exitCode -ne 0 -and $case5.json.status -eq 'BLOCKED') $case5

$case6 = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $validatorPath, '-Mode', 'All', '-Workspace', $rootComplete, '-ForceFallbackSecretScan')
Add-TestResult $results 'validator All passes complete fixture with fallback secret scan' ($case6.exitCode -eq 0 -and $case6.json.status -eq 'PASS' -and $case6.json.secretScan.engine -eq 'fallback-regex') $case6

$rootSecret = New-TestRoot 'secret-fallback'
$fixtureSecret = ('client_' + 'sec' + 'ret') + '=' + ('abc' + '123456789')
Set-Content -LiteralPath (Join-Path $rootSecret 'sample.txt') -Value $fixtureSecret -Encoding UTF8
$case7 = Invoke-JsonCommand @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $validatorPath, '-Mode', 'SecretScan', '-Workspace', $rootSecret, '-ForceFallbackSecretScan')
Add-TestResult $results 'fallback secret scan detects probable secret' ($case7.exitCode -ne 0 -and $case7.json.status -eq 'FAIL' -and $case7.json.secretScan.engine -eq 'fallback-regex') $case7

$failed = @($results | Where-Object { $_.status -ne 'PASS' })
$summary = [PSCustomObject]@{
    status = if ($failed.Count -eq 0) { 'PASS' } else { 'FAIL' }
    passed = @($results | Where-Object { $_.status -eq 'PASS' }).Count
    failed = $failed.Count
    tests = $results
}

$summary | ConvertTo-Json -Depth 12

if ($summary.status -ne 'PASS') {
    exit 2
}

exit 0
