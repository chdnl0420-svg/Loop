# Quality-First Policy

Result quality outranks token savings, time savings, convenience, and implementation speed.

## Required Behavior

- Spend extra effort when it improves correctness, coverage, safety, or maintainability.
- Run additional verification instead of returning a faster unverified answer.
- Preserve detailed reasoning in artifacts when it helps future agents continue safely.
- Re-run verification after every fix.
- Treat design artifacts as testable outputs, not informal notes.

## Forbidden Shortcuts

- Do not skip a test or review because it is slow.
- Do not compress multiple features into one scenario.
- Do not say "implemented" without evidence.
- Do not promote a layer because the change looks obvious.
- Do not weaken acceptance criteria to match the implementation.

## Hard Tooling Limit

If tooling is unavailable or a check is impossible in the environment, report BLOCKED with the exact missing tool, command, credential, or artifact. Do not replace unavailable evidence with optimism.
