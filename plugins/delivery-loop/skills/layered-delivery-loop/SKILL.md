---
name: layered-delivery-loop
description: Orchestrate a quality-first layered software delivery workflow where each layer is completed, verified, fixed, and promoted before the next layer starts. Use when the agent must build or change software through loop manifest, source artifact inventory, product scope, user flow, technical design, data/domain, screen/design system, interface contract, task breakdown, traceability audit, one-feature-one-scenario verification, TDD planning, coding standards, worktree isolation, implementation, quality/metric/judgment gates, independent review, PR operations, completion audit, and evidence reporting.
---

# Layered Delivery Loop

## Common Enforcement Rules

- MUST re-read the root `loop.md` before starting each layer.
- MUST re-read `loop.md` immediately before recording PASS and compare it against the current layer's artifacts, tests, review notes, and evidence.
- MUST NOT use advisory, permission, probability, convenience, or vague quality wording in procedural requirements.
- MUST express procedures, gates, artifacts, verification, and promotion conditions with `MUST`, `MUST NOT`, `FAIL`, `BLOCKED`, or `PASS only when`.
- MUST define selection conditions, judgment criteria, and evidence requirements for every allowed choice.
- MUST NOT skip `loop.md` rereads, traceability audit, tests, review, evidence, or Layer Result writing to save tokens, time, or effort.
- MUST NOT skip a layer because the task looks simple, repeated, already understood, or covered by context.
- A layer with a missing required artifact is FAIL or BLOCKED, never PASS.
- A layer with missing evidence is FAIL, never PASS.
- A verification command that was not run, failed to run, or has missing output makes the layer FAIL or BLOCKED.
- PASS only when all required artifacts, verification, evidence, and `loop.md` comparisons for the current layer exist and are recorded.
- Missing artifacts, weak evidence, skipped checks, or unclear judgment are FAIL.
- User approval, authentication, credentials, external authority, or policy decisions are BLOCKED boundaries; MUST NOT implement them, bypass them, or route around them.
- BLOCKED items MUST be recorded in the evidence report with the reason, required user decision, and unimplemented scope.

## Core Rule

Run one layer at a time. Do not start the next layer until the current layer has a PASS result with evidence.

Quality is the top priority. Do not skip analysis, scenarios, tests, reviews, or evidence collection to save tokens, time, or effort. If an action improves result quality, do it even when it is inefficient.

## Requirement Wording Gate

Layer instructions, layer artifacts, and layer-skill updates must use mandatory wording: `must`, `do not`, `only when`, `BLOCKED`, `FAIL`, and `PASS only when`.

Requirement lines must not use advisory, permission, convenience, probability, or vague quality adjectives. Any such term in a requirement line is FAIL until replaced with an observable condition, a binary gate, or an explicit escalation path.

## Required References

Read these references before coordinating a layered run:

- `references/layer-contract.md` for the required Layer Result format.
- `references/promotion-rules.md` for pass, retry, rollback, and previous-layer rework rules.
- `references/feature-scenario-loop.md` for the one-feature-one-scenario requirement.
- `references/quality-first.md` for the quality-over-efficiency policy.
- `references/human-escalation.md` for changes that require user approval.
- `references/pr-loop-rules.md` before any PR, CI, review, or deployment monitoring work.
- `references/video-anthropic-alignment.md` before changing runtime automation, loop supervision, or promptless workflow claims.
- `references/runtime-automation.md` before configuring promptless loop execution, local guards, CI gates, or protected-action blocking.
- `references/large-project-v2.md` before claiming large-project readiness, configuring ownership checks, schema validators, secret scanning, or PR/CI evidence.

## Layer Order

Use this layer order. Replace it only when the project already documents a stricter process:

1. `layer-loop-manifest`
2. `layer-source-artifact-inventory`
3. `layer-product-scope`
4. `layer-user-flow`
5. `layer-technical-design`
6. `layer-data-domain`
7. `layer-screen-design-system`
8. `layer-interface-contract`
9. `layer-task-breakdown`
10. `layer-traceability-audit`
11. `layer-feature-scenario`
12. `layer-tdd-plan`
13. `layer-coding-standards`
14. `layer-worktree-isolation`
15. `layer-code-implementation`
16. `layer-quality-gate`
17. `layer-metric-gate`
18. `layer-judgment-gate`
19. `layer-independent-review`
20. `layer-pr-operations`
21. `layer-completion-audit`
22. `layer-evidence-report`

## Operating Workflow

1. Discover existing project instructions and design artifacts before asking questions.
2. Create or update root `loop.md` through `layer-loop-manifest`.
3. Freeze authoritative source artifacts through `layer-source-artifact-inventory`.
4. Execute only the current layer's work.
5. Produce the required Layer Result.
6. Run `layer-traceability-audit` before accepting feature scenarios.
7. If the layer FAILs, return to the implementation or source layer named by the failure and repeat.
8. If any later layer exposes a defect in an earlier layer, return to the earliest responsible layer.
9. Run `layer-completion-audit` before `layer-evidence-report`.
10. Continue until `layer-evidence-report` produces a final report with evidence for every implemented feature.

## Runtime Automation

For promptless loop operation, use `references/runtime-automation.md`, `scripts/Invoke-LayeredLoopRunner.ps1`, and `scripts/Invoke-LayeredLoopGuard.ps1`.

- MUST use `loop.json` plus `scripts/loop.schema.json` as the v2 machine-readable state source. `loop.md` remains the human supervisor record and the fallback state source only when `loop.json` is absent.
- MUST use `scripts/Invoke-LayeredLoopValidator.ps1` for schema, layer, ownership, secret scan, and PR status validation before claiming large-project readiness.
- MUST use the runner to select the next layer from `loop.json` state in portable local automation, falling back to exact `loop.md` Layer Result blocks only for v1 compatibility.
- MUST run the guard in `PreToolUse` mode before protected commands through every configured native hook, CI job, scheduled task, or local runner.
- MUST run the guard in `Stop` mode before ending an autonomous loop turn, merge-readiness report, or final evidence report.
- MUST treat guard status `FAIL` as a return to the earliest responsible layer.
- MUST treat guard status `BLOCKED` as a human escalation boundary.
- MUST NOT claim Anthropic-style promptless operation unless protected actions are checked by the runtime guard or a stricter native hook/sandbox policy.
- MUST NOT claim full large-project autonomy, automatic merge readiness, or production-change approval from this portable runtime. PASS means the local v2 guard, schema, validators, and recorded evidence passed inside their documented authority.

## Large Project v2 Gates

Large-project use is PASS only when:

- `loop.json` exists, validates against `scripts/loop.schema.json`, and lists every required layer in order.
- Each PASS layer has direct evidence in `loop.json` and a matching `loop.md` Layer Result.
- Layer validators for loop manifest, product scope, TDD plan, quality gate, completion audit, and evidence report PASS or record DEGRADED evidence where external tools are unavailable.
- CODEOWNERS is read and changed files are matched when present. Missing CODEOWNERS is DEGRADED evidence, not BLOCKED.
- Secret scanning uses `gitleaks` when available. If unavailable, fallback regex scanning MUST run and record that fallback was used.
- PR/CI status uses `gh` when available and authenticated. Missing `gh`, missing authentication, or no current PR is DEGRADED or BLOCKED according to the layer context and MUST be recorded.
- Auth, authorization, database migration, billing/payment, credential, secret, security policy, deployment, production state, push, and merge boundaries remain hard gates that require explicit user authority.

## Feature Scenario Gate

Every feature must have exactly one primary verification scenario before implementation starts. Implement one feature, verify it against that scenario immediately, and repeat implementation plus verification until the scenario PASSes. Do not move to the next feature while the current feature scenario is FAIL, BLOCKED, or unverified.

## Safety Defaults

- Do not push, merge, delete branches, alter production state, or change remote configuration unless the user explicitly asks.
- Stop and ask when a change touches database schema, data loss risk, authentication, authorization, payment, secrets, security policy, product scope expansion, or a conflict with documented requirements.
- Use local changes plus evidence reporting for PR operations. Perform remote actions only after explicit remote authority is granted.
