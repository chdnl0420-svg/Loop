---
name: layer-coding-standards
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Identify and apply coding conventions inside the layered-delivery-loop workflow. Use before implementation when the agent must inspect AGENTS.md, CLAUDE.md, project rules, language conventions, formatting, naming, architecture, test, security, and local style requirements.
---

# Layer Coding Standards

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

Ensure implementation follows project-specific and language-specific rules before code changes begin.

## Inputs

Inspect `AGENTS.md`, `CLAUDE.md`, README, formatter/linter configs, existing code style, test patterns, and any user-specified convention files.

## Outputs

Define:

- Required conventions
- Commands that enforce conventions
- Files or patterns to avoid changing
- Security or language-specific constraints
- Project-specific instructions that override baseline rules

## Verification

PASS only when all coding rules that affect the current change are known or explicitly marked unavailable. If C# code will be written or changed in the L9ASIA client context, the configured L9ASIA client coding convention file must be read before implementation.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
