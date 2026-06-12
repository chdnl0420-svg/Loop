---
name: layer-independent-review
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Perform an independent review inside the layered-delivery-loop workflow. Use after quality, metric, and judgment gates when the agent must inspect the feature from a separate reviewer perspective for regressions, missing scenarios, contract mismatch, security/privacy risk, performance risk, and untested behavior before PR operations or final reporting.
---

# Layer Independent Review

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

Review the work as if the implementer is wrong until evidence proves otherwise.

## Inputs

Inspect diff, feature scenario, TDD plan, test evidence, metrics, judgment rationale, prior layer outputs, and project rules.

## Review Focus

- Behavioral regression
- Missing acceptance criteria
- Scenario mismatch
- API/data/screen contract mismatch
- Security or privacy risk
- Performance or reliability risk
- Missing tests or weak evidence
- Scope creep

## Verification

PASS only when findings are either resolved or explicitly documented as residual risk with user-visible evidence. Any actionable finding returns to the responsible layer.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
