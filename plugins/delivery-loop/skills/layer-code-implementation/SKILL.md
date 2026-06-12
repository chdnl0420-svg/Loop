---
name: layer-code-implementation
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Implement exactly one feature at a time inside the layered-delivery-loop workflow. Use after feature scenario, TDD plan, coding standards, and isolation decisions are complete, and return to implementation repeatedly until that feature's scenario PASSes.
---

# Layer Code Implementation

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

Implement one feature only, preserving the scenario and prior layer contracts.

## Inputs

Inspect the selected feature scenario, TDD plan, coding standards, interface contract, data/domain model, screen/design plan, and existing code.

## Rules

- Implement one feature at a time.
- Do not broaden scope to make implementation easier.
- Do not modify the scenario after implementation starts unless an earlier layer is updated first.
- Remove only unused code made unused by this implementation.
- After every fix, rerun the feature scenario verification path.

## Verification

PASS only when the code is ready for `layer-quality-gate` and the feature scenario has an executable verification path. If the scenario FAILs, return here or to the earliest responsible prior layer.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
