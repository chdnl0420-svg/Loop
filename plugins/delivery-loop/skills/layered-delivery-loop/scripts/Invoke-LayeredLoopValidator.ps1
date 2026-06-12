param(
    [ValidateSet('All', 'Schema', 'Layer', 'Ownership', 'SecretScan', 'PrStatus')]
    [string]$Mode = 'All',

    [string]$Workspace = (Get-Location).Path,

    [string]$LoopJson = '',

    [string]$LoopFile = '',

    [ValidateSet('all', 'loop-manifest', 'product-scope', 'tdd-plan', 'quality-gate', 'completion-audit', 'evidence-report')]
    [string]$LayerValidator = 'all',

    [switch]$ForceFallbackSecretScan
)

$ErrorActionPreference = 'Stop'

$scriptRoot = Split-Path -Parent $PSCommandPath
. (Join-Path $scriptRoot 'LayeredLoop.Common.ps1')

function Test-TextMarker {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Text,
        [string]$Marker,
        [string]$Validator
    )

    if ($Text -notmatch [regex]::Escape($Marker)) {
        Add-LayeredLoopIssue $Issues 'FAIL' "$Validator-missing-marker" "$Validator requires marker: $Marker" $Marker
    }
}

function Invoke-LayerValidator {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Validator,
        [object]$State,
        [string]$LoopText
    )

    switch ($Validator) {
        'loop-manifest' {
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Layered Delivery Loop v2' -Validator $Validator
            foreach ($layer in (Get-LayeredLoopRequiredLayers)) {
                Test-TextMarker -Issues $Issues -Text $LoopText -Marker $layer -Validator $Validator
            }
        }
        'product-scope' {
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Product Scope' -Validator $Validator
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Acceptance Criteria' -Validator $Validator
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Non-Goals' -Validator $Validator
        }
        'tdd-plan' {
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'TDD Plan' -Validator $Validator
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'failing evidence' -Validator $Validator
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'verification command' -Validator $Validator
        }
        'quality-gate' {
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Quality Gate' -Validator $Validator
            $qualityGates = Get-LayeredLoopProperty $State 'qualityGates'
            $commands = @(Get-LayeredLoopProperty $qualityGates 'commands')
            if ($commands.Count -eq 0) {
                Add-LayeredLoopIssue $Issues 'FAIL' 'quality-gate-no-commands' 'quality-gate validator requires command evidence' 'qualityGates.commands'
            }
        }
        'completion-audit' {
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Completion Audit Checklist' -Validator $Validator
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker '[x]' -Validator $Validator
        }
        'evidence-report' {
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Evidence Report' -Validator $Validator
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Verification Commands' -Validator $Validator
            Test-TextMarker -Issues $Issues -Text $LoopText -Marker 'Remaining Limits' -Validator $Validator
        }
    }
}

$issues = [System.Collections.Generic.List[object]]::new()
$resolvedWorkspace = (Resolve-Path -LiteralPath $Workspace).Path
$resolvedLoopJson = Resolve-LayeredLoopPath -Root $resolvedWorkspace -PathValue $LoopJson -DefaultName 'loop.json'
$resolvedLoopFile = Resolve-LayeredLoopPath -Root $resolvedWorkspace -PathValue $LoopFile -DefaultName 'loop.md'

$state = $null
$loopText = ''
if ($Mode -in @('All', 'Schema', 'Layer')) {
    $state = Get-LayeredLoopJson -Path $resolvedLoopJson -Issues $issues -MissingIsFail
    Test-LayeredLoopJsonSchema -State $state -Issues $issues -StatePath $resolvedLoopJson

    if (-not (Test-Path -LiteralPath $resolvedLoopFile)) {
        Add-LayeredLoopIssue $issues 'FAIL' 'missing-loop-md' 'loop.md is required for layer validators' $resolvedLoopFile
    }
    else {
        $loopText = Get-Content -LiteralPath $resolvedLoopFile -Encoding UTF8 -Raw
    }
}

if ($Mode -in @('All', 'Layer')) {
    $validators = if ($LayerValidator -eq 'all') { Get-LayeredLoopRequiredValidators } else { @($LayerValidator) }
    foreach ($validator in $validators) {
        Invoke-LayerValidator -Issues $issues -Validator $validator -State $state -LoopText $loopText
    }
}

$ownership = $null
if ($Mode -in @('All', 'Ownership')) {
    $ownership = Test-LayeredLoopOwnership -Issues $issues -Root $resolvedWorkspace
}

$secretScan = $null
if ($Mode -in @('All', 'SecretScan')) {
    $secretScan = Invoke-LayeredLoopSecretScan -Issues $issues -Root $resolvedWorkspace -ForceFallback:$ForceFallbackSecretScan
}

$prStatus = $null
if ($Mode -in @('All', 'PrStatus')) {
    $prStatus = Test-LayeredLoopPrStatus -Issues $issues -Root $resolvedWorkspace
}

$status = Get-LayeredLoopStatusFromIssues -Issues $issues
$result = [PSCustomObject]@{
    mode = $Mode
    workspace = $resolvedWorkspace
    loopJson = $resolvedLoopJson
    loopFile = $resolvedLoopFile
    status = $status
    ownership = $ownership
    secretScan = $secretScan
    prStatus = $prStatus
    issues = $issues
}

$result | ConvertTo-Json -Depth 10

if ($status -eq 'BLOCKED' -or $status -eq 'FAIL') {
    exit 2
}

exit 0
