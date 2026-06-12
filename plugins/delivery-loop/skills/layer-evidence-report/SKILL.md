---
name: layer-evidence-report
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Produce the final evidence report inside the layered-delivery-loop workflow. Use after completion audit passes so the agent reports source artifact inventory, traceability matrix, features implemented, scenarios verified, commands run, PR state, metrics, judgment findings, residual risks, human escalations, and why completion is justified.
---

# Layer Evidence Report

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

Replace "implemented" with objective evidence.

## Inputs

Inspect Source Artifact Inventory, Traceability Matrix, Completion Audit, every Layer Result, feature scenario result, command output, diff summary, PR state, metrics, review findings, and unresolved risks.

## Required Report

Include:

- Goal
- Source Artifact Inventory result
- Traceability Matrix result
- Features completed
- Scenario per feature and PASS evidence
- Files changed
- Commands/tests/checks run
- Metrics collected
- Judgment scores and rationale
- PR/CI/review/deployment state for PR, CI, review, or deployment work
- Completion Audit result
- Human escalations or decisions
- Residual risks
- Items not done

## Verification

PASS only when `layer-completion-audit` has PASS evidence, every implemented feature has scenario evidence, every promoted layer has a Layer Result, Source Artifact Inventory is reported, Traceability Matrix is reported, and Completion Audit findings are reported. If evidence is missing, return to the responsible evidence-producing layer.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
