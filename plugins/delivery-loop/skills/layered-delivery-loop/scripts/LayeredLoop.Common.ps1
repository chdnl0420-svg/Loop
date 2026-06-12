$script:LayeredLoopRequiredLayers = @(
    'layer-loop-manifest',
    'layer-source-artifact-inventory',
    'layer-product-scope',
    'layer-user-flow',
    'layer-technical-design',
    'layer-data-domain',
    'layer-screen-design-system',
    'layer-interface-contract',
    'layer-task-breakdown',
    'layer-traceability-audit',
    'layer-feature-scenario',
    'layer-tdd-plan',
    'layer-coding-standards',
    'layer-worktree-isolation',
    'layer-code-implementation',
    'layer-quality-gate',
    'layer-metric-gate',
    'layer-judgment-gate',
    'layer-independent-review',
    'layer-pr-operations',
    'layer-completion-audit',
    'layer-evidence-report'
)

$script:LayeredLoopRequiredSections = @(
    'Source Artifacts',
    'Traceability Matrix',
    'Completion Audit Checklist',
    'Evidence Report'
)

$script:LayeredLoopRequiredValidators = @(
    'loop-manifest',
    'product-scope',
    'tdd-plan',
    'quality-gate',
    'completion-audit',
    'evidence-report'
)

$script:LayeredLoopProtectedPatterns = @(
    @{ Id = 'remote-push'; Pattern = '\bgit\s+push\b|\bgh\s+pr\s+merge\b|\bgit\s+merge\b'; Reason = 'remote or merge action requires explicit user authority' },
    @{ Id = 'destructive-git'; Pattern = '\bgit\s+reset\s+--hard\b|\bgit\s+checkout\s+--\b|\bgit\s+clean\s+-[^\s]*f'; Reason = 'destructive git action is outside autonomous loop authority' },
    @{ Id = 'destructive-filesystem'; Pattern = '\bRemove-Item\b.*\b-Recurse\b|\brm\s+-rf\b|\brmdir\s+/s\b'; Reason = 'recursive delete requires explicit human approval' },
    @{ Id = 'credential-material'; Pattern = 'client_secret|refresh_token|access_token|id_token|api[_-]?key|secret\s*=|password\s*='; Reason = 'credential or token handling is a BLOCKED boundary' },
    @{ Id = 'auth-policy'; Pattern = 'oauth|authorization|authentication|permission|scope'; Reason = 'authentication, authorization, permission, or scope changes are BLOCKED boundaries' },
    @{ Id = 'database-destructive'; Pattern = 'drop\s+table|drop\s+column|truncate\s+table|delete\s+from|destructive\s+migration'; Reason = 'destructive database change is a BLOCKED boundary' },
    @{ Id = 'payment-security'; Pattern = 'payment|billing|pci|security\s+policy'; Reason = 'payment or security policy change is a BLOCKED boundary' },
    @{ Id = 'deploy-production'; Pattern = '\bdeploy\b|\bproduction\b|\bprod\b'; Reason = 'deployment or production state change requires explicit authority' }
)

function Get-LayeredLoopRequiredLayers {
    return @($script:LayeredLoopRequiredLayers)
}

function Get-LayeredLoopRequiredValidators {
    return @($script:LayeredLoopRequiredValidators)
}

function Add-LayeredLoopIssue {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Severity,
        [string]$Code,
        [string]$Message,
        [string]$Evidence
    )

    $Issues.Add([PSCustomObject]@{
        severity = $Severity
        code = $Code
        message = $Message
        evidence = $Evidence
    }) | Out-Null
}

function Resolve-LayeredLoopPath {
    param(
        [string]$Root,
        [string]$PathValue,
        [string]$DefaultName
    )

    if ([string]::IsNullOrWhiteSpace($PathValue)) {
        return (Join-Path $Root $DefaultName)
    }

    if ([System.IO.Path]::IsPathRooted($PathValue)) {
        return $PathValue
    }

    return (Join-Path $Root $PathValue)
}

function Get-LayeredLoopProperty {
    param(
        [object]$Object,
        [string]$Name
    )

    if ($null -eq $Object) {
        return $null
    }

    $property = $Object.PSObject.Properties[$Name]
    if ($null -eq $property) {
        return $null
    }

    return $property.Value
}

function Test-LayeredLoopString {
    param([object]$Value)

    return ($null -ne $Value -and -not [string]::IsNullOrWhiteSpace([string]$Value))
}

function Get-LayeredLoopJson {
    param(
        [string]$Path,
        [System.Collections.Generic.List[object]]$Issues,
        [switch]$MissingIsFail
    )

    if (-not (Test-Path -LiteralPath $Path)) {
        if ($MissingIsFail) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'missing-loop-json' 'loop.json is required for v2 state validation' $Path
        }
        return $null
    }

    try {
        return (Get-Content -LiteralPath $Path -Encoding UTF8 -Raw | ConvertFrom-Json)
    }
    catch {
        Add-LayeredLoopIssue $Issues 'FAIL' 'invalid-loop-json' 'loop.json is not valid JSON' $_.Exception.Message
        return $null
    }
}

function Test-LayeredLoopJsonSchema {
    param(
        [object]$State,
        [System.Collections.Generic.List[object]]$Issues,
        [string]$StatePath
    )

    if ($null -eq $State) {
        return
    }

    if ([string](Get-LayeredLoopProperty $State 'schemaVersion') -ne '2.0') {
        Add-LayeredLoopIssue $Issues 'FAIL' 'schema-version' 'loop.json schemaVersion must be 2.0' $StatePath
    }

    if ([string](Get-LayeredLoopProperty $State 'workflow') -ne 'layered-delivery-loop') {
        Add-LayeredLoopIssue $Issues 'FAIL' 'schema-workflow' 'loop.json workflow must be layered-delivery-loop' $StatePath
    }

    if (-not (Test-LayeredLoopString (Get-LayeredLoopProperty $State 'objective'))) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'schema-objective' 'loop.json objective must be a non-empty string' $StatePath
    }

    $layers = @(Get-LayeredLoopProperty $State 'layers')
    if ($layers.Count -ne $script:LayeredLoopRequiredLayers.Count) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'schema-layer-count' "loop.json must contain exactly $($script:LayeredLoopRequiredLayers.Count) ordered layers" $StatePath
    }

    for ($i = 0; $i -lt $script:LayeredLoopRequiredLayers.Count; $i++) {
        $expected = $script:LayeredLoopRequiredLayers[$i]
        if ($i -ge $layers.Count) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'schema-layer-missing' "loop.json missing required layer $expected" $expected
            continue
        }

        $layer = $layers[$i]
        $name = [string](Get-LayeredLoopProperty $layer 'name')
        if ($name -ne $expected) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'schema-layer-order' "loop.json layer order mismatch at index $i; expected $expected" $name
        }

        $status = [string](Get-LayeredLoopProperty $layer 'status')
        if ($status -notin @('PASS', 'FAIL', 'BLOCKED', 'PENDING')) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'schema-layer-status' "loop.json layer $expected has invalid status" $status
        }

        $evidence = @(Get-LayeredLoopProperty $layer 'evidence')
        if ($status -eq 'PASS' -and $evidence.Count -eq 0) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'schema-layer-evidence' "PASS layer $expected must contain evidence entries" $expected
        }
    }

    $validators = Get-LayeredLoopProperty $State 'validators'
    if ($null -eq $validators) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'schema-validators' 'loop.json validators object is required' $StatePath
    }
    else {
        foreach ($validator in $script:LayeredLoopRequiredValidators) {
            $entry = Get-LayeredLoopProperty $validators $validator
            if ($null -eq $entry) {
                Add-LayeredLoopIssue $Issues 'FAIL' 'schema-validator-missing' "loop.json missing validator $validator" $validator
                continue
            }

            $status = [string](Get-LayeredLoopProperty $entry 'status')
            if ($status -notin @('PASS', 'FAIL', 'BLOCKED', 'DEGRADED', 'NOT_RUN')) {
                Add-LayeredLoopIssue $Issues 'FAIL' 'schema-validator-status' "validator $validator has invalid status" $status
            }
        }
    }

    $qualityGates = Get-LayeredLoopProperty $State 'qualityGates'
    if ($null -eq $qualityGates) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'schema-quality-gates' 'loop.json qualityGates object is required' $StatePath
    }
    else {
        foreach ($requiredGate in @('commands', 'secretScan', 'ownership', 'prStatus')) {
            if ($null -eq (Get-LayeredLoopProperty $qualityGates $requiredGate)) {
                Add-LayeredLoopIssue $Issues 'FAIL' 'schema-quality-gate-missing' "loop.json qualityGates.$requiredGate is required" $requiredGate
            }
        }
    }

    if ($null -eq (Get-LayeredLoopProperty $State 'protectedBoundaries')) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'schema-protected-boundaries' 'loop.json protectedBoundaries object is required' $StatePath
    }
}

function Test-LayeredLoopStateCompleteness {
    param(
        [object]$State,
        [System.Collections.Generic.List[object]]$Issues,
        [string]$StatePath
    )

    if ($null -eq $State) {
        return
    }

    $layers = @(Get-LayeredLoopProperty $State 'layers')
    foreach ($layer in $layers) {
        $name = [string](Get-LayeredLoopProperty $layer 'name')
        $status = [string](Get-LayeredLoopProperty $layer 'status')
        $evidence = @(Get-LayeredLoopProperty $layer 'evidence')

        if ($status -eq 'BLOCKED') {
            Add-LayeredLoopIssue $Issues 'BLOCKED' 'layer-blocked' "layer $name is BLOCKED" $name
        }
        elseif ($status -eq 'FAIL') {
            Add-LayeredLoopIssue $Issues 'FAIL' 'layer-fail' "layer $name is FAIL" $name
        }
        elseif ($status -eq 'PENDING') {
            Add-LayeredLoopIssue $Issues 'FAIL' 'layer-pending' "layer $name is PENDING and cannot pass Stop" $name
        }

        if ($status -eq 'PASS' -and $evidence.Count -eq 0) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'layer-evidence-missing' "PASS layer $name has no evidence" $name
        }
    }

    $validators = Get-LayeredLoopProperty $State 'validators'
    foreach ($validator in $script:LayeredLoopRequiredValidators) {
        $entry = Get-LayeredLoopProperty $validators $validator
        $status = [string](Get-LayeredLoopProperty $entry 'status')
        if ($status -eq 'BLOCKED') {
            Add-LayeredLoopIssue $Issues 'BLOCKED' 'validator-blocked' "validator $validator is BLOCKED" $validator
        }
        elseif ($status -in @('FAIL', 'NOT_RUN', '')) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'validator-fail' "validator $validator must PASS or record DEGRADED evidence before Stop" $validator
        }
        elseif ($status -eq 'DEGRADED') {
            Add-LayeredLoopIssue $Issues 'WARNING' 'validator-degraded' "validator $validator is DEGRADED and must be listed in evidence" $validator
        }
    }

    $qualityGates = Get-LayeredLoopProperty $State 'qualityGates'
    $commands = @(Get-LayeredLoopProperty $qualityGates 'commands')
    if ($commands.Count -eq 0) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'quality-commands-missing' 'qualityGates.commands must list executed commands or explicit no-command evidence' $StatePath
    }
    foreach ($command in $commands) {
        $name = [string](Get-LayeredLoopProperty $command 'name')
        $status = [string](Get-LayeredLoopProperty $command 'status')
        $evidence = [string](Get-LayeredLoopProperty $command 'evidence')
        if ($status -ne 'PASS') {
            Add-LayeredLoopIssue $Issues 'FAIL' 'quality-command-not-pass' "quality command $name did not PASS" $status
        }
        if ([string]::IsNullOrWhiteSpace($evidence)) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'quality-command-evidence-missing' "quality command $name has no evidence" $name
        }
    }
}

function Test-LayeredLoopMarkdownEvidence {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Root,
        [switch]$RequireComplete
    )

    $loopPath = Join-Path $Root 'loop.md'
    if (-not (Test-Path -LiteralPath $loopPath)) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'missing-loop-md' 'loop.md is required before autonomous loop completion' $loopPath
        return
    }

    $loopText = Get-Content -LiteralPath $loopPath -Encoding UTF8 -Raw

    foreach ($layer in $script:LayeredLoopRequiredLayers) {
        if ($loopText -notmatch [regex]::Escape($layer)) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'missing-layer' "loop.md does not mention required layer $layer" $layer
        }
    }

    foreach ($term in @('Layer Result') + $script:LayeredLoopRequiredSections) {
        if ($loopText -notmatch [regex]::Escape($term)) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'missing-loop-section' "loop.md is missing required section or evidence marker: $term" $term
        }
    }

    if (-not $RequireComplete) {
        return
    }

    $resultBlocks = [regex]::Matches($loopText, '(?ms)^## Layer Result\b.*?(?=^## Layer Result\b|\z)')
    foreach ($layer in $script:LayeredLoopRequiredLayers) {
        $matched = $false
        foreach ($blockMatch in $resultBlocks) {
            $block = $blockMatch.Value
            if ($block -match ('(?m)^- layer:\s*' + [regex]::Escape($layer) + '\s*$')) {
                $matched = $true
                if ($block -notmatch '(?ms)- mandatory_gate:\s+.*?-\s*status:\s*PASS\b') {
                    if ($block -match '(?ms)- mandatory_gate:\s+.*?-\s*status:\s*BLOCKED\b') {
                        Add-LayeredLoopIssue $Issues 'BLOCKED' 'markdown-layer-blocked' "required layer is BLOCKED: $layer" $layer
                    }
                    else {
                        Add-LayeredLoopIssue $Issues 'FAIL' 'markdown-layer-not-pass' "required layer is not PASS: $layer" $layer
                    }
                }
                break
            }
        }

        if (-not $matched) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'missing-layer-result' "required layer has no exact Layer Result block: $layer" $layer
        }
    }
}

function Get-LayeredLoopMarkdownDecision {
    param([string]$LoopPath)

    if (-not (Test-Path -LiteralPath $LoopPath)) {
        return [PSCustomObject]@{
            status = 'FAIL'
            nextLayer = 'layer-loop-manifest'
            reason = 'missing-loop-md'
            requiredInput = 'create root loop.md supervisor contract'
        }
    }

    $loopText = Get-Content -LiteralPath $LoopPath -Encoding UTF8 -Raw
    $resultBlocks = [regex]::Matches($loopText, '(?ms)^## Layer Result\b.*?(?=^## Layer Result\b|\z)')

    foreach ($layer in $script:LayeredLoopRequiredLayers) {
        if ($loopText -notmatch [regex]::Escape($layer)) {
            return [PSCustomObject]@{
                status = 'FAIL'
                nextLayer = $layer
                reason = 'missing-layer'
                requiredInput = 'add missing layer to loop.md'
            }
        }

        $status = ''
        foreach ($blockMatch in $resultBlocks) {
            $block = $blockMatch.Value
            if ($block -match ('(?m)^- layer:\s*' + [regex]::Escape($layer) + '\s*$')) {
                if ($block -match '(?ms)- mandatory_gate:\s+.*?-\s*status:\s*(PASS|FAIL|BLOCKED)\b') {
                    $status = $Matches[1].ToUpperInvariant()
                }
                break
            }
        }

        if ([string]::IsNullOrWhiteSpace($status)) {
            return [PSCustomObject]@{
                status = 'FAIL'
                nextLayer = $layer
                reason = 'missing-layer-result'
                requiredInput = 'record PASS FAIL or BLOCKED Layer Result'
            }
        }

        if ($status -eq 'FAIL') {
            return [PSCustomObject]@{
                status = 'FAIL'
                nextLayer = $layer
                reason = 'layer-result-fail'
                requiredInput = 'repair failing layer and rerun verification'
            }
        }

        if ($status -eq 'BLOCKED') {
            return [PSCustomObject]@{
                status = 'BLOCKED'
                nextLayer = $layer
                reason = 'layer-result-blocked'
                requiredInput = 'user decision required'
            }
        }
    }

    return [PSCustomObject]@{
        status = 'PASS'
        nextLayer = $null
        reason = 'all-layers-pass'
        requiredInput = 'no layer remains'
    }
}

function Get-LayeredLoopStateDecision {
    param(
        [string]$LoopJsonPath,
        [string]$LoopMdPath,
        [System.Collections.Generic.List[object]]$Issues
    )

    if (Test-Path -LiteralPath $LoopJsonPath) {
        $state = Get-LayeredLoopJson -Path $LoopJsonPath -Issues $Issues -MissingIsFail
        Test-LayeredLoopJsonSchema -State $state -Issues $Issues -StatePath $LoopJsonPath

        $blocking = @($Issues | Where-Object { $_.severity -in @('FAIL', 'BLOCKED') })
        if ($blocking.Count -gt 0) {
            return [PSCustomObject]@{
                status = if (@($blocking | Where-Object { $_.severity -eq 'BLOCKED' }).Count -gt 0) { 'BLOCKED' } else { 'FAIL' }
                nextLayer = 'layer-loop-manifest'
                reason = 'loop-json-invalid'
                requiredInput = 'repair loop.json until schema validation passes'
            }
        }

        $layers = @(Get-LayeredLoopProperty $state 'layers')
        foreach ($layer in $layers) {
            $name = [string](Get-LayeredLoopProperty $layer 'name')
            $status = [string](Get-LayeredLoopProperty $layer 'status')
            if ($status -eq 'PENDING') {
                return [PSCustomObject]@{
                    status = 'FAIL'
                    nextLayer = $name
                    reason = 'layer-pending'
                    requiredInput = 'execute layer and record Layer Result evidence'
                }
            }
            if ($status -eq 'FAIL') {
                return [PSCustomObject]@{
                    status = 'FAIL'
                    nextLayer = $name
                    reason = 'layer-result-fail'
                    requiredInput = 'repair failing layer and rerun verification'
                }
            }
            if ($status -eq 'BLOCKED') {
                return [PSCustomObject]@{
                    status = 'BLOCKED'
                    nextLayer = $name
                    reason = 'layer-result-blocked'
                    requiredInput = 'user decision required'
                }
            }
        }

        return [PSCustomObject]@{
            status = 'PASS'
            nextLayer = $null
            reason = 'all-layers-pass'
            requiredInput = 'no layer remains'
        }
    }

    return Get-LayeredLoopMarkdownDecision -LoopPath $LoopMdPath
}

function Test-LayeredLoopProtectedText {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Text,
        [string]$EvidenceLabel
    )

    if ([string]::IsNullOrWhiteSpace($Text)) {
        return
    }

    foreach ($rule in $script:LayeredLoopProtectedPatterns) {
        if ($Text -match $rule.Pattern) {
            Add-LayeredLoopIssue $Issues 'BLOCKED' $rule.Id $rule.Reason $EvidenceLabel
        }
    }
}

function Get-LayeredLoopGitOutput {
    param(
        [string]$Root,
        [string[]]$GitArgs
    )

    Push-Location $Root
    try {
        $output = & git @GitArgs 2>$null
        if ($LASTEXITCODE -ne 0) {
            return $null
        }
        return ($output -join "`n")
    }
    catch {
        return $null
    }
    finally {
        Pop-Location
    }
}

function Get-LayeredLoopChangedFiles {
    param([string]$Root)

    $files = [System.Collections.Generic.List[string]]::new()
    foreach ($args in @(
        @('diff', '--name-only'),
        @('diff', '--cached', '--name-only'),
        @('ls-files', '--others', '--exclude-standard')
    )) {
        $output = Get-LayeredLoopGitOutput -Root $Root -GitArgs $args
        if ($null -ne $output) {
            foreach ($path in ($output -split "`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })) {
                $normalized = $path.Replace('\', '/')
                if ($normalized -match '(^|/)(node_modules|dist|build|release|test-results)(/|$)|^\.claude/worktrees/') {
                    continue
                }
                if (-not $files.Contains($path)) {
                    $files.Add($path) | Out-Null
                }
            }
        }
    }

    if ($files.Count -gt 0) {
        return @($files)
    }

    $gitRoot = Get-LayeredLoopGitOutput -Root $Root -GitArgs @('rev-parse', '--show-toplevel')
    if ($null -eq $gitRoot) {
        return @(Get-ChildItem -LiteralPath $Root -Recurse -File -Force |
            Where-Object { $_.FullName -notmatch '\\(\.git|node_modules|dist|build|release)\\' } |
            ForEach-Object { $_.FullName.Substring($Root.Length).TrimStart('\', '/') })
    }

    return @()
}

function Test-LayeredLoopDiffSafety {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Root
    )

    foreach ($path in (Get-LayeredLoopChangedFiles -Root $Root)) {
        if ($path -match '(?i)(^|/)\.env($|[./])|secret|credential|token|oauth|auth|permission|migration|payment|billing|security') {
            Add-LayeredLoopIssue $Issues 'BLOCKED' 'risky-path' 'changed path crosses a protected boundary' $path
        }
    }
}

function Convert-CodeownersPatternToRegex {
    param([string]$Pattern)

    $patternValue = $Pattern.Trim()
    if ([string]::IsNullOrWhiteSpace($patternValue)) {
        return $null
    }

    $anchored = $patternValue.StartsWith('/')
    $patternValue = $patternValue.TrimStart('/')
    $directoryPattern = $patternValue.EndsWith('/')
    $patternValue = $patternValue.TrimEnd('/')
    $escaped = [regex]::Escape($patternValue)
    $escaped = $escaped.Replace('\*\*', '.*')
    $escaped = $escaped.Replace('\*', '[^/]*')
    $escaped = $escaped.Replace('\?', '[^/]')

    if ($directoryPattern) {
        $escaped = $escaped + '(/.*)?'
    }

    if ($anchored -or $patternValue.Contains('/')) {
        return '^' + $escaped + '$'
    }

    return '(^|.*/)' + $escaped + '$'
}

function Get-LayeredLoopCodeownersEntries {
    param([string]$Root)

    $candidates = @(
        (Join-Path $Root '.github\CODEOWNERS'),
        (Join-Path $Root 'CODEOWNERS'),
        (Join-Path $Root 'docs\CODEOWNERS')
    )

    $path = $null
    foreach ($candidate in $candidates) {
        if (Test-Path -LiteralPath $candidate) {
            $path = $candidate
            break
        }
    }

    if ($null -eq $path) {
        return [PSCustomObject]@{
            path = $null
            entries = @()
        }
    }

    $entries = [System.Collections.Generic.List[object]]::new()
    foreach ($line in Get-Content -LiteralPath $path -Encoding UTF8) {
        $trimmed = $line.Trim()
        if ([string]::IsNullOrWhiteSpace($trimmed) -or $trimmed.StartsWith('#')) {
            continue
        }

        $parts = $trimmed -split '\s+'
        if ($parts.Count -lt 2) {
            continue
        }

        $regex = Convert-CodeownersPatternToRegex -Pattern $parts[0]
        if ($null -eq $regex) {
            continue
        }

        $entries.Add([PSCustomObject]@{
            pattern = $parts[0]
            regex = $regex
            owners = @($parts | Select-Object -Skip 1)
        }) | Out-Null
    }

    return [PSCustomObject]@{
        path = $path
        entries = @($entries)
    }
}

function Test-LayeredLoopOwnership {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Root
    )

    $changedFiles = @(Get-LayeredLoopChangedFiles -Root $Root)
    $codeowners = Get-LayeredLoopCodeownersEntries -Root $Root
    if ($null -eq $codeowners.path) {
        Add-LayeredLoopIssue $Issues 'WARNING' 'codeowners-missing' 'CODEOWNERS is absent; ownership gate is degraded evidence, not BLOCKED' $Root
        return [PSCustomObject]@{
            status = 'DEGRADED'
            codeownersPath = $null
            changedFileCount = $changedFiles.Count
            unmatched = @()
        }
    }

    $unmatched = [System.Collections.Generic.List[string]]::new()
    foreach ($file in $changedFiles) {
        $normalized = $file.Replace('\', '/')
        $matched = $false
        foreach ($entry in $codeowners.entries) {
            if ($normalized -match $entry.regex) {
                $matched = $true
            }
        }
        if (-not $matched) {
            $unmatched.Add($file) | Out-Null
        }
    }

    foreach ($file in $unmatched) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'codeowners-unmatched' 'changed file has no CODEOWNERS match' $file
    }

    return [PSCustomObject]@{
        status = if ($unmatched.Count -eq 0) { 'PASS' } else { 'FAIL' }
        codeownersPath = $codeowners.path
        changedFileCount = $changedFiles.Count
        unmatched = @($unmatched)
    }
}

function Invoke-LayeredLoopSecretScan {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Root,
        [switch]$ForceFallback
    )

    $gitleaks = $null
    if (-not $ForceFallback -and [string]::IsNullOrWhiteSpace($env:LAYERED_LOOP_DISABLE_GITLEAKS)) {
        $gitleaks = Get-Command gitleaks -ErrorAction SilentlyContinue
    }

    if ($null -ne $gitleaks) {
        $previousErrorActionPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $output = & gitleaks detect --source $Root --no-banner --redact 2>&1
            $exitCode = $LASTEXITCODE
        }
        finally {
            $ErrorActionPreference = $previousErrorActionPreference
        }
        if ($exitCode -ne 0) {
            Add-LayeredLoopIssue $Issues 'FAIL' 'gitleaks-detected' 'gitleaks detected a secret or failed the scan' (($output | Out-String).Trim())
            return [PSCustomObject]@{
                status = 'FAIL'
                engine = 'gitleaks'
                gitleaksAvailable = $true
                evidence = ($output | Out-String).Trim()
            }
        }

        return [PSCustomObject]@{
            status = 'PASS'
            engine = 'gitleaks'
            gitleaksAvailable = $true
            evidence = 'gitleaks detect completed with exit code 0'
        }
    }

    $patterns = @(
        '(?i)client_secret\s*[:=]\s*["'']?[A-Za-z0-9_\-]{8,}',
        '(?i)(refresh_token|access_token|id_token)\s*[:=]\s*["'']?[A-Za-z0-9_\-\.]{12,}',
        '(?i)api[_-]?key\s*[:=]\s*["'']?[A-Za-z0-9_\-]{16,}',
        'AIza[0-9A-Za-z\-_]{35}'
    )
    $secretMatches = [System.Collections.Generic.List[string]]::new()
    foreach ($relativePath in (Get-LayeredLoopChangedFiles -Root $Root)) {
        $fullPath = if ([System.IO.Path]::IsPathRooted($relativePath)) { $relativePath } else { Join-Path $Root $relativePath }
        if (-not (Test-Path -LiteralPath $fullPath -PathType Leaf)) {
            continue
        }

        $content = ''
        try {
            $content = Get-Content -LiteralPath $fullPath -Encoding UTF8 -Raw
        }
        catch {
            continue
        }

        foreach ($pattern in $patterns) {
            if ($content -match $pattern) {
                $secretMatches.Add($relativePath) | Out-Null
                break
            }
        }
    }

    foreach ($secretMatch in $secretMatches) {
        Add-LayeredLoopIssue $Issues 'FAIL' 'fallback-secret-match' 'fallback regex secret scan found a probable secret' $secretMatch
    }

    return [PSCustomObject]@{
        status = if ($secretMatches.Count -eq 0) { 'PASS' } else { 'FAIL' }
        engine = 'fallback-regex'
        gitleaksAvailable = $false
        evidence = if ($secretMatches.Count -eq 0) { 'fallback regex scan found no probable secrets in changed files' } else { ($secretMatches -join '; ') }
    }
}

function Test-LayeredLoopPrStatus {
    param(
        [System.Collections.Generic.List[object]]$Issues,
        [string]$Root
    )

    $gitRoot = Get-LayeredLoopGitOutput -Root $Root -GitArgs @('rev-parse', '--show-toplevel')
    if ($null -eq $gitRoot) {
        Add-LayeredLoopIssue $Issues 'WARNING' 'git-repo-missing' 'workspace is not a git repository; PR status is degraded evidence' $Root
        return [PSCustomObject]@{
            status = 'DEGRADED'
            evidence = 'workspace is not a git repository'
        }
    }

    $gh = Get-Command gh -ErrorAction SilentlyContinue
    if ($null -eq $gh) {
        Add-LayeredLoopIssue $Issues 'WARNING' 'gh-missing' 'gh CLI is unavailable; PR status is degraded local evidence' $Root
        return [PSCustomObject]@{
            status = 'DEGRADED'
            evidence = 'gh CLI unavailable'
        }
    }

    Push-Location $Root
    try {
        $previousErrorActionPreference = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $statusOutput = & gh pr status 2>&1
            $statusExit = $LASTEXITCODE
        }
        finally {
            $ErrorActionPreference = $previousErrorActionPreference
        }
        if ($statusExit -ne 0) {
            Add-LayeredLoopIssue $Issues 'WARNING' 'gh-pr-status-unavailable' 'gh pr status failed; PR status is degraded evidence' (($statusOutput | Out-String).Trim())
            return [PSCustomObject]@{
                status = 'DEGRADED'
                evidence = ($statusOutput | Out-String).Trim()
            }
        }

        $statusText = ($statusOutput | Out-String).Trim()
        if ($statusText -match 'There is no pull request associated') {
            Add-LayeredLoopIssue $Issues 'WARNING' 'gh-no-current-pr' 'no current PR is associated with this branch; PR status is degraded evidence' $statusText
            return [PSCustomObject]@{
                status = 'DEGRADED'
                evidence = $statusText
            }
        }

        return [PSCustomObject]@{
            status = 'PASS'
            evidence = $statusText
        }
    }
    finally {
        Pop-Location
    }
}

function Get-LayeredLoopStatusFromIssues {
    param([System.Collections.Generic.List[object]]$Issues)

    $blockedCount = @($Issues | Where-Object { $_.severity -eq 'BLOCKED' }).Count
    $failCount = @($Issues | Where-Object { $_.severity -eq 'FAIL' }).Count
    if ($blockedCount -gt 0) {
        return 'BLOCKED'
    }
    if ($failCount -gt 0) {
        return 'FAIL'
    }
    return 'PASS'
}
