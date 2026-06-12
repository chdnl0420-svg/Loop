---
name: layer-traceability-audit
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Audit cross-document traceability inside the layered-delivery-loop workflow before feature scenarios and tests are accepted.
---

# Layer Traceability Audit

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

Prove that product requirements, technical design, user flows, data/domain, screens, tasks, scenarios, and tests match before implementation planning proceeds.

## Inputs

Inspect Source Artifact Inventory, product scope, user flow, technical design, data/domain, screen/design system, interface contract, task breakdown, and available test evidence.

## Required Artifact

Produce a Traceability Matrix. Each acceptance criterion MUST map to:

- product requirement source
- user flow
- technical design decision
- data/domain model or state
- screen or UI state
- interface contract
- task
- feature scenario
- test evidence or planned test

## Rules

- A matrix row without evidence for a required column is FAIL.
- A requirement that appears in one artifact and disappears from downstream artifacts is FAIL.
- A downstream task, screen, data field, or test with no upstream requirement is FAIL unless product scope explicitly marks it as required infrastructure.
- A conflict between PRD, TRD, user flow, data/domain, screen/design, task, or test artifacts is FAIL.
- Authentication, credentials, authorization, payment, security policy, destructive database change, external authority, and product-scope expansion are BLOCKED boundaries.

## Verification

PASS only when every acceptance criterion has a complete evidence-backed matrix row, every downstream artifact has upstream justification, and every conflict is resolved or recorded as BLOCKED.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
