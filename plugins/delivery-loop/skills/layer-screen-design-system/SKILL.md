---
name: layer-screen-design-system
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Define and validate screen, UI state, and design-system alignment inside the layered-delivery-loop workflow. Use when the agent must map user flows to screens, components, states, layout behavior, visual consistency, accessibility expectations, and design-system constraints before interface contracts or implementation.
---

# Layer Screen Design System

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

Make sure the feature is visible, usable, and consistent with the existing UI or design system.

## Inputs

Inspect user flows, product scope, existing screens, components, routes, styles, design tokens, accessibility patterns, and frontend conventions.

## Outputs

Define:

- Screen or view list
- Component/state mapping
- Empty, loading, error, disabled, permission, and success states
- Design-system components or tokens to reuse
- Accessibility and responsive expectations

## Verification

PASS only when every user flow has a screen or UI state and every visible interaction has a design-system-compatible representation. If the UI exposes data or behavior not in prior layers, return to the responsible layer.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
