# Promotion Rules

## Promotion

Promote to the next layer only when the current layer's `next_layer_ready` is true.

## Same-Layer Retry

When a layer produces defects confined to that layer, apply the fix and rerun that layer's verification. Repeat until PASS, BLOCKED, or human escalation.

## Previous-Layer Rework

Return to the earliest responsible previous layer when the current layer reveals:

- Missing product requirement or acceptance criterion.
- User flow mismatch.
- Technical design contradiction.
- Data/domain model gap.
- Screen/design-system mismatch.
- Interface/API contract mismatch.
- Missing task breakdown.
- Missing feature scenario.
- Test plan that cannot verify the scenario.

## Stop Conditions

Stop and report instead of promoting when:

- The same failure repeats and needs a decision.
- Required tooling, credentials, or repo state is unavailable.
- A human escalation boundary is hit.
- Evidence cannot be collected.

## No Efficiency-Based Skips

Do not skip a layer because it is slow, verbose, expensive, or expected to pass. Skip only when the current `loop.md` explicitly removes the layer from this run and explains why.
