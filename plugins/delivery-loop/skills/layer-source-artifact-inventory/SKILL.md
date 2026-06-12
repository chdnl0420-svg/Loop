---
name: layer-source-artifact-inventory
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Fix the authoritative source artifact list inside the layered-delivery-loop workflow before product scope and downstream design work proceed.
---

# Layer Source Artifact Inventory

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

Freeze the source artifact inventory so later layers know which documents and outputs are authoritative.

## Inputs

Inspect `loop.md`, user goals, repository instructions, PRD, TRD, user-flow documents, data/domain documents, screen/design documents, task lists, test plans, CI or operations documents, and existing implementation notes.

## Required Artifact

Produce a Source Artifact Inventory with these rows:

- PRD
- TRD
- user flow
- data/domain
- screen/design
- task
- test
- operations

Each row MUST contain artifact name, path or source, status, evidence, and owner decision. Status MUST be exactly `present`, `missing`, `not applicable`, or `BLOCKED`.

## Rules

- `present` requires an inspected path, file, command output, or explicit user-provided source.
- `missing` requires the downstream layer that must create or compensate for the artifact.
- `not applicable` requires a reason tied to the current product scope.
- `BLOCKED` requires the exact user decision or external state required.
- MUST NOT promote a layer when an artifact is unclear, guessed, or inferred without evidence.

## Verification

PASS only when every required artifact row exists, every row has one allowed status, and every non-present row has an explicit downstream action or BLOCKED reason. If an authoritative artifact is unclear, record FAIL or BLOCKED.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
