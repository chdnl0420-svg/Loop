---
name: layer-feature-scenario
description: DO NOT AUTO-TRIGGER. Invoked only by the layered-delivery-loop orchestrator via explicit Skill call; do not trigger on keywords alone. Write and validate one primary verification scenario per feature inside the layered-delivery-loop workflow. Use before implementation of each feature so the agent knows exactly how the feature will be tested, what PASS means, what evidence must be collected, and where to return on failure.
---

# Layer Feature Scenario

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

Guarantee that every feature has a verification scenario before implementation.

## Inputs

Inspect task breakdown, acceptance criteria, user flows, interface contracts, screen states, and data/domain expectations.

## Required Scenario

For each feature, create exactly one primary scenario using:

```markdown
## Feature Scenario
- feature_id:
- feature_name:
- user_goal:
- preconditions:
- implementation_scope:
- scenario_steps:
- expected_result:
- verification_method:
- pass_criteria:
- evidence_to_collect:
- fail_return_layer:
```

## Verification

PASS only when every feature scheduled for implementation has one scenario, the scenario is testable, and PASS/FAIL criteria are objective. If a scenario cannot be written, return to the missing source layer.

End with the Layer Result format from `../layered-delivery-loop/references/layer-contract.md`.
