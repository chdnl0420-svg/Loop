---
name: layer-interface-contract
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Define and validate interface contracts inside the layered-delivery-loop workflow. Use when the agent must align APIs, commands, DTOs, events, routes, inputs, outputs, errors, and UI-to-backend contracts with user flows, screen design, and data/domain models before implementation.
---

# Layer Interface Contract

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

Define how layers talk to each other before code is changed.

## Inputs

Inspect user flows, screen design, data/domain model, existing API contracts, routes, commands, DTOs, events, error models, and clients.

## Outputs

Define:

- Inputs and outputs
- API/command/event/route contracts
- DTO or payload shape
- Error and validation response behavior
- Contract compatibility notes

## Verification

PASS only when documented contracts satisfy every screen interaction and user flow. If a contract requires data not modeled earlier, return to `layer-data-domain`.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
