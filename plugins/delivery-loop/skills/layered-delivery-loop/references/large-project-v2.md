# Large Project v2 Contract

This reference defines what `layered-delivery-loop` may claim for large projects.

## Status Claim

The workflow is a portable local layered workflow v2. It MUST be described as a supporting enforcement layer for large repositories, not as a fully autonomous approval system.

PASS means:

- The local supervisor record exists in `loop.md`.
- The machine-readable state exists in `loop.json`.
- `loop.json` validates against `scripts/loop.schema.json`.
- The guard and validator scripts passed in the current workspace.
- Protected boundaries are detected locally and reported as FAIL or BLOCKED.

PASS does not mean:

- A human reviewer approved the PR.
- A remote branch was pushed.
- CI required checks passed on the remote provider unless CI evidence was actually collected.
- Auth, database, billing, payment, credential, secret, security policy, deployment, or production changes are approved.
- The system may merge without user authority.

## Required Files

Large-project v2 use MUST include:

- `loop.md` for human-readable supervisor evidence.
- `loop.json` for machine-readable state.
- `scripts/layered-loop/loop.schema.json`.
- `scripts/layered-loop/LayeredLoop.Common.ps1`.
- `scripts/layered-loop/Invoke-LayeredLoopGuard.ps1`.
- `scripts/layered-loop/Invoke-LayeredLoopRunner.ps1`.
- `scripts/layered-loop/Invoke-LayeredLoopValidator.ps1`.
- Runtime fixture tests.

## Validator Requirements

The validator MUST run these checks before large-project readiness is claimed:

| Validator | PASS only when |
|---|---|
| `loop-manifest` | `loop.md` declares v2 and lists every required layer. |
| `product-scope` | Product Scope, Acceptance Criteria, and Non-Goals exist. |
| `tdd-plan` | TDD Plan records failing evidence and verification commands. |
| `quality-gate` | Quality Gate exists and `loop.json.qualityGates.commands` records command evidence. |
| `completion-audit` | Completion Audit Checklist exists and contains checked items. |
| `evidence-report` | Evidence Report, Verification Commands, and Remaining Limits exist. |

## Ownership Gate

When CODEOWNERS exists, changed files MUST match at least one CODEOWNERS rule. Unmatched changed files are FAIL.

When CODEOWNERS is absent, ownership is DEGRADED evidence, not BLOCKED. The evidence report MUST state that owner approval could not be validated locally.

## Secret Scan Gate

The secret scan MUST use `gitleaks` when the executable is available.

When `gitleaks` is unavailable, fallback regex scanning MUST run. The result MUST record:

- `engine = fallback-regex`
- `gitleaksAvailable = false`
- whether probable secrets were found

Fallback scanning is weaker than `gitleaks`; the evidence report MUST state that limitation.

## PR And CI Gate

When `gh` is available and authenticated, PR validation MUST inspect PR status and available check/review state.

When `gh` is missing, unauthenticated, or no PR exists, PR status is DEGRADED evidence unless the current layer requires a remote PR decision. If the layer requires remote PR decision and `gh` evidence cannot be collected, the layer is BLOCKED.

CI MUST run:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Test-LayeredLoopRuntime.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Invoke-LayeredLoopValidator.ps1 -Mode All -Workspace .
npm run typecheck
npm test
npm run build
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Invoke-LayeredLoopRunner.ps1 -Mode RunOnce -Workspace .
```

Projects that do not use Node MUST replace the typecheck, test, and build commands with project-specific equivalents and record those replacements in `loop.json.qualityGates.commands`.

## Hook Integration

PreToolUse equivalent:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Invoke-LayeredLoopGuard.ps1 -Mode PreToolUse -Workspace . -Command "<command>"
```

Stop equivalent:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Invoke-LayeredLoopGuard.ps1 -Mode Stop -Workspace .
```

Native Codex or Claude hooks SHOULD call these commands, but native hooks, sandboxing, and permission modes remain the higher-authority enforcement layer. If native hooks are not configured, the evidence report MUST say `portable-guard-only`.

## Hard Gates

These changes are BLOCKED without explicit user authority:

- Remote push, merge, deploy, release, or production state change.
- Destructive git or recursive filesystem deletion.
- Auth, authorization, permission, role, OAuth scope, or token handling.
- Database schema, destructive migration, or irreversible data transformation.
- Payment, billing, financial, compliance, credential, secret, encryption, or security policy behavior.

## Usage Example

1. Create or update `loop.md`.
2. Create or update `loop.json`.
3. Run layer work one layer at a time.
4. Run `Invoke-LayeredLoopValidator.ps1 -Mode All -Workspace .`.
5. Run the project quality commands.
6. Run `Invoke-LayeredLoopRunner.ps1 -Mode RunOnce -Workspace .`.
7. Record the validator, quality command, runner, guard, ownership, secret scan, and PR/CI evidence in the Evidence Report.
