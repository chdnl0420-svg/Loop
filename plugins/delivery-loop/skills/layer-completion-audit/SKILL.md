---
name: layer-completion-audit
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Run the final completion audit inside the layered-delivery-loop workflow before the evidence report is allowed to pass.
---

# Layer Completion Audit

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

Decide whether the work is allowed to say complete before the final evidence report.

## Inputs

Inspect `loop.md`, Source Artifact Inventory, Traceability Matrix, every Layer Result, quality gate output, metric gate output, judgment gate output, independent review, PR operations output, implementation diff, command output, and unresolved risks.

## Required Artifact

Produce a Completion Audit Checklist with one row per promoted layer and one row per BLOCKED item. Each row MUST include expected evidence, observed evidence, status, and required action.

## Rules

- A PASS Layer Result without `loop.md` comparison evidence is FAIL.
- A PASS Layer Result without required artifacts is FAIL.
- A PASS Layer Result without verification evidence is FAIL.
- A BLOCKED item with implementation traces is FAIL.
- A missing Source Artifact Inventory is FAIL.
- A missing Traceability Matrix is FAIL.
- A missing quality, metric, judgment, independent review, or PR operations result required by `loop.md` is FAIL.
- Unapproved authentication, credentials, authorization, payment, security policy, destructive database change, external authority, or policy decision work is FAIL or BLOCKED.

## Verification

PASS only when the checklist proves every required layer passed with evidence, every BLOCKED item stayed unimplemented, and every unresolved risk is recorded for the evidence report.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
