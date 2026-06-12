---
name: layer-worktree-isolation
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Decide whether git worktree or other isolation is required inside the layered-delivery-loop workflow. Use before risky, parallel, long-running, experimental, or PR-related implementation to avoid conflicts and preserve rollback options.
---

# Layer Worktree Isolation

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

Decide whether the current feature requires isolation before implementation or independent review.

## Inputs

Inspect git status, branch state, existing uncommitted changes, task risk, file overlap, PR state, and whether independent agents or parallel work will be used.

## Outputs

Define:

- Isolation required: yes/no
- Reason
- Current dirty worktree risks
- Rollback/checkpoint strategy
- Worktree or branch decision with command, or `none` with justification

## Verification

PASS only when implementation proceeds without overwriting unrelated changes and rollback path is documented. Escalate if unrelated dirty changes block isolation.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
