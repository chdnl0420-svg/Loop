---
name: layer-data-domain
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Define and validate the data and domain layer inside the layered-delivery-loop workflow. Use when the agent must align entities, value objects, state, persistence, schemas, migrations, and domain rules with product scope, user flows, and technical design before implementation proceeds.
---

# Layer Data Domain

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

Document the feature's data, state, and domain representation with explicit invariants and no hidden assumptions.

## Inputs

Inspect technical design, user flows, existing models, schemas, migrations, repositories, state stores, serialization formats, and persistence rules.

## Outputs

Define:

- Domain concepts and invariants
- Data fields and relationships
- State transitions
- Persistence or migration needs
- Backward compatibility and data safety constraints

## Verification

PASS only when every required user flow is represented without hidden schema, state, or migration assumptions. Escalate before destructive migration or data loss risk.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
