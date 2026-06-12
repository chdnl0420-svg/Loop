---
name: layer-metric-gate
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Run measurable quality gates inside the layered-delivery-loop workflow. Use when the agent must collect numeric or observable metrics such as coverage, response time, bundle size, accessibility, memory, FPS, API failure rate, error logs, or scenario-specific counts before judgment review.
---

# Layer Metric Gate

## Common Enforcement Rules

- MUST re-read the root `loop.md` before starting this layer.
- MUST re-read `loop.md` immediately before recording PASS and compare it against this layer's artifacts, tests, review notes, and evidence.
- MUST NOT use advisory, permission, probability, convenience, or vague quality wording in procedural requirements.
- MUST express procedures, gates, artifacts, verification, and promotion conditions with `MUST`, `MUST NOT`, `FAIL`, `BLOCKED`, or `PASS only when`.
- MUST define selection conditions, judgment criteria, and evidence requirements for every allowed choice.
- MUST NOT skip `loop.md` rereads, traceability audit, tests, review, evidence, or Layer Result writing to save tokens, time, or effort.
- MUST NOT skip a layer because the task looks simple, repeated, already understood, or covered by context.
- A layer with a missing required artifact is FAIL or BLOCKED, never PASS.
- A layer with missing evidence is FAIL, never PASS.
- A verification command that was not run, failed to run, or has missing output makes the layer FAIL or BLOCKED.
- PASS only when all required artifacts, verification, evidence, and `loop.md` comparisons for this layer exist and are recorded.
- Missing artifacts, weak evidence, skipped checks, or unclear judgment are FAIL.
- User approval, authentication, credentials, external authority, or policy decisions are BLOCKED boundaries; MUST NOT implement them, bypass them, or route around them.
- BLOCKED items MUST be recorded in the evidence report with the reason, required user decision, and unimplemented scope.

## Purpose

Collect measurable evidence instead of relying only on binary test success.

## Inputs

Inspect `loop.md`, feature scenario, quality gate results, project type, performance tools, coverage tools, logs, and CI outputs.

## Metrics

Select metrics required by `loop.md`, the feature scenario, or the changed subsystem. Examples:

- Test coverage
- Response time or latency
- Bundle size
- Accessibility score or WCAG checks
- Memory usage
- FPS or frame time
- Error log count
- API failure rate
- Scenario-specific counts such as repeated schedule instances

## Verification

PASS only when required metrics are collected and meet thresholds, or when `loop.md` explicitly states no metric gate applies to this feature. Missing tooling is BLOCKED, not PASS.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
