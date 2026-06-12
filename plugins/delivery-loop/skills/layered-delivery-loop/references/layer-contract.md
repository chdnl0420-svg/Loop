# Layer Contract

Every layer skill must finish with this exact section.

```markdown
## Layer Result
- layer:
- input_sources_checked:
- output_created_or_updated:
- mandatory_gate:
  - status: PASS|FAIL|BLOCKED
  - evidence:
- measurable_gate:
  - metrics:
  - evidence:
- judgment_gate:
  - score_1_to_5:
  - rationale:
  - required_action_if_below_5:
- defects_found:
- fixes_applied:
- previous_layer_rework_needed:
- next_layer_ready:
- human_escalation:
```

## Gate Rules

- `mandatory_gate.status` is PASS only when every required binary check passes.
- `measurable_gate.metrics` must contain concrete numbers, command results, artifact names, or a named reason the current layer has no required numeric measure.
- `judgment_gate.score_1_to_5` must include a rationale. A score below 5 must include a required action.
- `next_layer_ready` is true only when the mandatory gate is PASS, no previous-layer rework is needed, and no human escalation is pending.
- If evidence is missing, mark the layer FAIL or BLOCKED. Never infer PASS from confidence alone.

## Evidence Quality

Use direct evidence: test output, build output, lint/typecheck result, PR check status, diff summary, screenshots, logs, or file paths. Use summaries only when they point to the underlying evidence.
