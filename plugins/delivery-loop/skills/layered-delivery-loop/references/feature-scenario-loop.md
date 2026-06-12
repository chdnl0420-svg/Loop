# Feature Scenario Loop

Every feature must have one primary verification scenario before implementation starts.

## Required Scenario Format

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

## Execution Rule

For each feature:

1. Write the Feature Scenario.
2. Write the TDD/test plan for that scenario.
3. Implement only that feature.
4. Verify immediately using the scenario.
5. If PASS, record evidence and move to the next feature.
6. If FAIL, return to `fail_return_layer`, fix, and rerun the same scenario.

Do not batch multiple feature implementations before scenario verification. Do not change the scenario to make an implementation pass unless the product/user-flow layer is updated first.

## Scenario PASS

PASS requires evidence for all pass criteria. Manual inspection is valid only when automated verification is blocked by missing tooling, unavailable target access, or non-automatable visual judgment; record what was inspected and what was observed.
