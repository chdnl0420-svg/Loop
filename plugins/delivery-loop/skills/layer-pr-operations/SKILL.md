---
name: layer-pr-operations
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Monitor PR, CI, review, merge-readiness, and deployment signals inside the layered-delivery-loop workflow. Use when the agent must inspect GitHub PR state, latest commit checks, review comments, unresolved conversations, merge blockers, CI logs, and authorized local fixes without pushing or merging unless explicitly authorized.
---

# Layer PR Operations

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

Reduce human refresh work while respecting remote-operation boundaries.

## Inputs

Inspect git status, branch, remote, PR number or current branch PR, CI status, review comments, check logs, deployment status, and `loop.md` PR rules.

## Required Checks

When `gh` is available, use the JSON fields described in `../layered-delivery-loop/references/pr-loop-rules.md`.

Confirm:

- PR exists and targets the expected base.
- Status checks are for the latest commit.
- Required checks pass or failures are classified.
- Review state is known.
- Merge blockers are known.
- Unresolved risks are reported.

## Authority

Use local fixes plus report. Do not push, merge, delete branches, or deploy unless the user explicitly requests it.

## Verification

PASS only when PR state is known, failures are classified, authorized local fixes are applied or listed, and merge-readiness evidence is reported. Escalate for remote action or protected-risk changes.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
