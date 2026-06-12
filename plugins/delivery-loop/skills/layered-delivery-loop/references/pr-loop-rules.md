# PR Loop Rules

Use this reference before PR, CI, review, deployment, or merge-readiness work.

## Local Authority

Use local inspection, local fixes, and evidence reporting. Do not push, merge, close, reopen, delete branches, or deploy unless the user explicitly requests that action.

## Required PR Checks

When `gh` is available, inspect:

```powershell
gh pr status
gh pr view --json number,title,state,isDraft,headRefName,baseRefName,mergeable,mergeStateStatus,reviewDecision,statusCheckRollup,reviews,comments,files,latestReviews
```

For each failing check with accessible logs, inspect the CI logs. Confirm results are for the latest commit on the PR branch.

## Failure Classification

Classify failures as:

- lint-format
- typecheck
- unit-test
- integration-test
- e2e-test
- build
- migration
- security-secret
- review-comment-simple
- review-comment-scope-risk
- merge-conflict
- deployment
- unknown

## Local Auto-Fix Candidates

Apply local-only fixes only for lint, typecheck, simple test failures, missing tests for documented behavior, documentation drift, and simple review comments.

## Human Escalation

Escalate for DB schema, data loss, auth, permission, payment, security, product direction, scope expansion, merge conflicts requiring strategy, failed deployment, or any remote action.

## Merge-Readiness Report

When checks pass, produce a report with PR number, latest commit, check summary, review state, unresolved risks, local changes made, and whether user action is needed.
