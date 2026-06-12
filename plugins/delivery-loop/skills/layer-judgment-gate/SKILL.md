---
name: layer-judgment-gate
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Run evidence-backed judgment evaluation inside the layered-delivery-loop workflow. Use when the agent must rate architecture fit, maintainability, user-flow naturalness, error message quality, scope discipline, and residual risk with a 1-to-5 score, rationale, and required actions before promotion.
---

# Layer Judgment Gate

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

Apply human-like evaluation with evidence, not self-congratulatory scoring.

## Inputs

Inspect all prior layer outputs, implementation diff, quality gate results, metric gate results, user flows, design, and `loop.md` rubric.

## Required Judgments

Rate these required dimensions from 1 to 5:

- Architecture fit
- Maintainability
- User-flow naturalness
- Error message clarity
- Scope discipline
- Safety and operational risk

Every score must include rationale. Any score below 5 must include required action.

## Verification

PASS only when all required scores include evidence and no required action remains. If required action exists, return to the responsible layer.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
