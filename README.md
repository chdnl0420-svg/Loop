# Layered Delivery Loop — Claude Code plugin marketplace

A quality-first **loop engineering** plugin for [Claude Code](https://docs.anthropic.com/en/docs/claude-code).
Instead of giving the model a one-shot prompt, you hand it a supervisor loop: it runs work
**layer by layer**, and each layer must PASS its gates **with evidence** before it is allowed to
promote to the next one.

> "From the age of writing prompts to the age of designing loops."

## What you get

One plugin, **`delivery-loop`**, containing 23 skills:

- **`delivery-loop:layered-delivery-loop`** — the orchestrator. This is the only skill you invoke.
- **22 layer skills** (`delivery-loop:layer-*`) — invoked **only** by the orchestrator. They are
  marked `DO NOT AUTO-TRIGGER`, so they never fire on a stray keyword.

The 22 layers, in order:

```
loop-manifest -> source-artifact-inventory -> product-scope -> user-flow ->
technical-design -> data-domain -> screen-design-system -> interface-contract ->
task-breakdown -> traceability-audit -> feature-scenario -> tdd-plan ->
coding-standards -> worktree-isolation -> code-implementation -> quality-gate ->
metric-gate -> judgment-gate -> independent-review -> pr-operations ->
completion-audit -> evidence-report
```

### The three gates (per layer)

1. **Mandatory** — binary checks. Build / typecheck / lint / tests / no secret exposure. One failure = not done.
2. **Measurable** — numbers. Coverage, response time, bundle size, scenario-specific counts.
3. **Judgment** — a 1-to-5 score with a written rationale and a required action (no self-congratulatory scoring).

### Safety boundaries (it stops and asks)

Database schema, destructive migration, authentication / authorization, payment / billing,
security policy, remote push / merge / deploy — these are hard boundaries reported as **BLOCKED**;
the loop does not act on them without explicit user authority.

## Install

```bash
claude plugin marketplace add chdnl0420-svg/Loop
claude plugin install delivery-loop@delivery-loop
```

Restart Claude Code, then start a loop:

```
/delivery-loop:layered-delivery-loop  implement <your feature>
```

Disable any time:

```bash
claude plugin disable delivery-loop@delivery-loop
```

## Portable runtime (optional, PowerShell)

`plugins/delivery-loop/skills/layered-delivery-loop/scripts/` ships a portable enforcement layer
so the loop has machine-checkable gates, not just prose:

- `Invoke-LayeredLoopGuard.ps1` — checks commands / diffs / protected boundaries (PreToolUse / Stop modes, exit code 2 = block).
- `Invoke-LayeredLoopRunner.ps1` — selects the next layer from `loop.json` state (RunOnce stop gate).
- `Invoke-LayeredLoopValidator.ps1` — schema / layer / ownership / secret-scan / PR-status validation.
- `loop.schema.json` — machine-readable `loop.json` state contract.

In `references/runtime-automation.md`, `<plugin-root>` means the directory where the plugin is
installed (the folder that contains `skills/`). These scripts are a **portable guard**; native hooks,
sandboxing, and permission modes remain the higher-authority enforcement layer.

## Eval suite

`skills/layered-delivery-loop/eval/` ships a **frozen** portable scenario suite —
`scenarios-v1.md` (20 scenarios) and `rubric-v1.md` (PASS/FAIL criteria) — so the skill family's
behavior can be re-measured and regression-checked after any change. The runner doc-list and the
authors' run records are environment-specific (they contain absolute install paths) and are not
distributed; build your own runner by pointing a low-capability solver at the installed skill files,
then grade against `rubric-v1.md`. Known variance zones (grade by 3-trial majority): the no-UI
project case and the payment/auth escalation case.

## Status

- The runtime and the loop discipline are designed for Windows + PowerShell, but the loop documents
  themselves are platform-neutral.
- For GitHub flows the PR layer uses `gh`; for other VCS (e.g. Perforce) it branches to local
  evidence and reports limits rather than forcing remote actions.

## License

MIT. See [LICENSE](LICENSE).
