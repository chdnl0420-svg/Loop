---
name: layer-quality-gate
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Run mandatory binary quality gates inside the layered-delivery-loop workflow. Use after implementation or design changes to verify build, typecheck, lint, tests, migration checks, security-secret checks, and feature scenario PASS before metric or judgment evaluation.
---

# Layer Quality Gate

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

Run required binary checks. Any failed mandatory check means the feature is not complete.

## Inputs

Inspect feature scenario, TDD plan, implementation diff, project commands, CI configuration, and `loop.md` mandatory gates.

## Mandatory Gates

- Build success
- Typecheck success
- Lint/format check success
- Unit/integration/E2E tests required by the scenario
- Migration check for schema, persistence, or data transformation changes
- Secret exposure check for configuration, authentication, environment, build, or deployment changes
- Feature scenario PASS

## Verification

PASS only when every mandatory check passes with evidence. If any check fails, return to `layer-code-implementation` or the earliest source layer identified by the failure.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
