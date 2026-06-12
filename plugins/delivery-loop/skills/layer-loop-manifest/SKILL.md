---
name: layer-loop-manifest
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Create or update the root loop.md supervisor document inside the layered-delivery-loop workflow. Use when the agent must define the project-specific layer order, source artifact policy, traceability matrix policy, promotion gates, feature scenario policy, quality-first rule, human escalation boundaries, PR loop rules, completion audit checklist, and evidence requirements before implementation proceeds.
---

# Layer Loop Manifest

## Common Enforcement Rules

- MUST re-read the root `loop.md` before starting this layer when it exists.
- MUST read the newly created or updated `loop.md` immediately before recording PASS and compare it against this layer's artifacts, tests, review notes, and evidence.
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

Create or update root `loop.md`. This document is the project supervisor. It is not a new requirements document. It does not replace PRD, TRD, tasks, tests, operations documents, or coding conventions; it tells the agent what must be checked before saying work is complete.

## Inputs

Inspect user goals, existing PRD/TRD/tasks/user-flow/design/API/test documents, repo instructions, `AGENTS.md`, and available build/test commands.

## Required `loop.md` Sections

- Goal
- Source Artifacts
- Layer Order
- Promotion Rules
- Feature Scenario Policy
- Traceability Matrix
- Mandatory Gates
- Measurable Gates
- Judgment Rubric
- Human Escalation Boundaries
- PR Operations Loop
- Completion Audit Checklist
- Evidence Report Requirements

## Verification

PASS only when `loop.md` exists at the project root and defines Source Artifacts, Layer Order, promotion rules, one-feature-one-scenario rule, Traceability Matrix, quality-first policy, mandatory gates, measurable gates, judgment rubric, human escalation boundaries, PR operations loop, Completion Audit Checklist, and evidence report requirements.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
