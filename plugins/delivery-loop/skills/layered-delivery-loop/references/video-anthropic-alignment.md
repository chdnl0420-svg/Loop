# Video And Anthropic Alignment

This reference fixes the alignment target for `layered-delivery-loop`.

## Video Structure

The clipping document defines this work system:

1. A user gives a goal once.
2. The loop repeats until the goal meets stated gates.
3. `loop.md` sits above PRD, TRD, user flow, data, screens, tasks, coding rules, tests, and operations.
4. `loop.md` does not replace source artifacts.
5. Completion requires objective evidence.
6. Gates split into mandatory pass/fail checks, numeric metrics, and judgment scores.
7. Operational monitoring watches PR, CI, review, and deployment signals.
8. Automatic repair is limited to authorized local fixes.
9. DB schema, data loss, auth, permission, payment, security, product direction, and scope expansion are human escalation boundaries.

## Anthropic Structure

Current Anthropic and Claude Code sources define these enforcement parts:

- Hooks execute automatically at lifecycle events. `PreToolUse` blocks tool actions, and `Stop` blocks the end of a turn until feedback is handled: https://docs.anthropic.com/en/docs/claude-code/hooks
- Persistent project memory gives context, not hard enforcement. Claude Code docs state that blocking an action requires `PreToolUse`: https://docs.anthropic.com/en/docs/claude-code/memory
- Project settings hold team hooks, permissions, MCP servers, and plugins: https://docs.anthropic.com/en/docs/claude-code/settings
- Subagents use separate context, tools, prompts, permissions, hooks, and skills: https://docs.anthropic.com/en/docs/claude-code/sub-agents
- Anthropic separates predefined workflows from agents that dynamically control process and tool use: https://www.anthropic.com/engineering/building-effective-agents
- Long-running harnesses require an initializer, incremental coding sessions, and clear artifacts for the next session: https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents

## Current Fit

| Area | Current state | Required action |
|---|---|---|
| `loop.md` supervisor | PASS: skill requires root `loop.md` and Layer Result evidence | Keep as supervisor contract |
| Source artifacts | PASS: source inventory and traceability layers exist | Keep source artifact inventory before scope |
| Mandatory gates | PASS: quality gate and guard exist | Keep binary PASS/FAIL/BLOCKED output |
| Metric and judgment gates | PASS: metric and judgment layers exist | Keep numeric and reviewer-style gates |
| Runtime enforcement | PARTIAL: Guard exists, Runner absent | Add Runner and call Guard from Runner |
| Promptless continuation | PARTIAL: rules exist, no execution selector | Runner must select the next layer from state |
| Native hooks | BLOCKED: native hook attachment point is not configured | Report portable-guard-only |
| CI automation | BLOCKED: CI job is not configured | Report remaining CI work |
| Sandbox and subagents | BLOCKED: no runtime integration exists | Report remaining runtime work |

## Design Consequence

`layered-delivery-loop` remains a workflow harness, not a fully dynamic Anthropic agent runtime. The current deliverable MUST make the workflow harder to bypass by adding a portable Runner, strict Guard checks, weak-wording checks, and evidence requirements. Full promptless autonomy requires native hooks, sandbox policy, CI, and subagent execution.
