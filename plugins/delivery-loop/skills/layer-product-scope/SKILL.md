---
name: layer-product-scope
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Define and validate the product scope layer inside the layered-delivery-loop workflow. Use when the agent must turn a request into goals, non-goals, acceptance criteria, constraints, and scope boundaries before user flow, design, or implementation starts.
---

# Layer Product Scope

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

Define what will be built, what will not be built, and what must be true for the work to count as done.

## Inputs

Inspect the user request, existing PRD/issue/task docs, current behavior, known constraints, and root `loop.md` when present.

## Outputs

Produce or update product scope with:

- Goal
- Users or actors
- In scope
- Out of scope
- Acceptance criteria
- Constraints
- Open questions only when they block correct scope

## Verification

PASS only when every requested behavior has an acceptance criterion and every excluded behavior is explicitly out of scope. If a later layer needs behavior not covered here, return to this layer.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
