# Runtime Automation

This reference defines the runtime path for using `layered-delivery-loop` without repeated chat prompts.

## Purpose

Move repeated prompts into files, scripts, and automation entry points:

- `loop.md` holds the project-specific supervisor contract.
- `loop.json` holds the v2 machine-readable state. It MUST validate against `scripts/loop.schema.json` before Stop or large-project readiness can PASS.
- Layer skills define the work procedure.
- `scripts/Invoke-LayeredLoopValidator.ps1` runs schema, layer, ownership, secret scan, and PR status validators.
- `scripts/Invoke-LayeredLoopGuard.ps1` acts as the stop/pre-tool guard.
- `scripts/Invoke-LayeredLoopRunner.ps1` selects the next layer from `loop.json` state first, falls back to exact `loop.md` Layer Result blocks for v1 compatibility, and calls the stop guard in `RunOnce`.
- CI, scheduled jobs, or local task runners call the guard before ending work or before protected actions.

`<plugin-root>` in the commands below means the absolute directory where this plugin is installed (the folder that contains `skills\`). Replace it with your actual install path.

## Required Runtime Gates

### PreToolUse Equivalent

Before a command runs, call:

```powershell
powershell -ExecutionPolicy Bypass -File <plugin-root>\skills\layered-delivery-loop\scripts\Invoke-LayeredLoopGuard.ps1 -Mode PreToolUse -Workspace <project-root> -Command "<command>"
```

The command is BLOCKED when it crosses these boundaries:

- remote push, merge, deploy, or production state change
- destructive git action
- recursive delete
- credential or token handling
- authentication, authorization, permission, or OAuth scope change
- destructive database change
- payment or security policy change
- deployment or production state change

When `loop.json.status` is `PASS`, PreToolUse also validates completed state evidence, diff safety, CODEOWNERS ownership, and secret scan results before allowing the command. When the run is still in progress, PreToolUse MUST still validate command safety and `loop.json` schema without blocking safe implementation commands solely because later layers are pending.

### Stop Equivalent

Before ending an autonomous loop turn, call:

```powershell
powershell -ExecutionPolicy Bypass -File <plugin-root>\skills\layered-delivery-loop\scripts\Invoke-LayeredLoopGuard.ps1 -Mode Stop -Workspace <project-root>
```

The stop gate FAILs or BLOCKs when:

- `loop.md` is missing.
- `loop.json` is missing or invalid under the v2 schema.
- `loop.md` does not list all required layers.
- `loop.json` does not list all required layers in order.
- Source Artifacts, Traceability Matrix, Completion Audit Checklist, or Evidence Report markers are missing.
- Any required layer lacks an exact `## Layer Result` block with `- layer: <layer-name>` and `mandatory_gate.status`.
- A PASS layer in `loop.json` has no evidence.
- Required validators are missing, FAIL, BLOCKED, or NOT_RUN.
- Quality command evidence is missing.
- git diff crosses a protected boundary without explicit override.
- CODEOWNERS matching fails when CODEOWNERS exists.
- Secret scanning fails with `gitleaks` or fallback regex scanning.

### Validator Equivalent

Before large-project readiness, call:

```powershell
powershell -ExecutionPolicy Bypass -File <plugin-root>\skills\layered-delivery-loop\scripts\Invoke-LayeredLoopValidator.ps1 -Mode All -Workspace <project-root>
```

The validator MUST check:

- `loop.json` schema and required layer order.
- Layer validators for loop manifest, product scope, TDD plan, quality gate, completion audit, and evidence report.
- CODEOWNERS ownership matching when CODEOWNERS exists.
- Secret scan using `gitleaks` when available, otherwise fallback regex scan with fallback evidence recorded.
- PR status using `gh` when available; missing `gh`, missing authentication, or no PR is degraded evidence unless the current layer requires remote PR authority.

## Runner Contract

An autonomous runner MUST execute this loop:

1. Read the current goal.
2. Ensure `loop.md` exists or invoke `layer-loop-manifest`.
3. Determine the first missing, FAIL, or BLOCKED layer.
4. Execute only that layer.
5. Record a Layer Result.
6. Run the Stop equivalent.
7. Continue only when the stop gate returns PASS.
8. Stop on BLOCKED and report the exact user decision required.

The portable runner command is:

```powershell
powershell -ExecutionPolicy Bypass -File <plugin-root>\skills\layered-delivery-loop\scripts\Invoke-LayeredLoopRunner.ps1 -Mode RunOnce -Workspace <project-root>
```

The runner MUST output JSON with `status`, `nextLayer`, `reason`, `requiredInput`, `blocked`, `guard`, and `issues`. The runner MUST NOT claim to execute a layer or call an LLM. It selects the next layer and enforces the stop guard.

## CI Contract

CI MUST run the validator and Stop equivalent after tests and before merge readiness reporting. PR automation MUST run the PreToolUse equivalent before push, merge, deploy, credential, auth, permission, database, payment, or security commands.

Minimal Windows CI sequence:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Test-LayeredLoopRuntime.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Invoke-LayeredLoopValidator.ps1 -Mode All -Workspace .
npm run typecheck
npm test
npm run build
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\layered-loop\Invoke-LayeredLoopRunner.ps1 -Mode RunOnce -Workspace .
```

## Limits

This runtime guard is a portable enforcement layer. Native Codex or Claude runtime hooks, sandboxing, and permission modes are the higher-authority enforcement layer. They MUST call this guard or enforce a stricter policy. A workflow that lacks those runtime controls MUST be reported as portable-guard-only, not full promptless autonomy.

Large-project readiness means local v2 schema, validators, ownership checks, secret scan, PR/CI evidence collection, and hard boundary detection are configured. It MUST NOT be reported as human-free merge approval, production approval, credential approval, or security-policy approval.
