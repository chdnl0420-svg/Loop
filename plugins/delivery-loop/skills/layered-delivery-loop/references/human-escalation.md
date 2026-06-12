# Human Escalation Boundaries

Stop and ask the user before making or finalizing changes involving:

- Database schema changes.
- Data loss, destructive migration, or irreversible data transformation.
- Authentication, authorization, permission, role, or policy changes.
- Payment, billing, financial, or compliance behavior.
- Secrets, credential handling, encryption, security logging, or access control.
- Product scope expansion beyond documented requirements.
- Review feedback that conflicts with PRD, TRD, user flow, or `loop.md`.
- Tests passing while design intent changes.
- Push, merge, branch deletion, release, deployment, or production environment changes.

## Allowed Without Escalation

Allowed local-only changes when they stay inside documented scope:

- Lint fixes.
- Formatting fixes.
- Type error fixes.
- Missing tests for already documented behavior.
- Simple bug fixes supported by scenario evidence.
- Documentation updates that record the actual implementation.
- Naming cleanup requested by review comments when no API contract changes.

When in doubt, stop and report the uncertainty instead of expanding authority.

