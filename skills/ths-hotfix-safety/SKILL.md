---
name: ths-hotfix-safety
description: "Use only when an urgent <ORG_CODE> server-side or deployment hotfix is needed in the current architecture. Enforces inspect, risk explanation, minimal backup, explicit approval, mutation, verification, and backport notes. Warns on dirty git state, backups, and Codex leftovers."
---


# <ORG_CODE> Hotfix Safety

## Purpose

Use when the user explicitly needs an urgent hotfix on the current server/deploy setup. This skill prevents silent drift and lost changes.

## Required Flow

1. Inspect current state read-only.
2. Identify exact file/resource/container and environment.
3. Check dirty git state and existing backups.
4. Explain risk and blast radius.
5. Propose minimal change and exact backup path/name if file edit is needed.
6. Ask for explicit approval before mutation.
7. Apply only the approved change.
8. Verify runtime behavior.
9. Produce backport note: what changed, why, where it must be committed properly.

## Backup Naming

If a remote file edit is approved, use deterministic names:

```text
<file>.bak.codex-<topic>-YYYYMMDD-HHMMSS
```

Do not create multiple backups for repeated attempts unless content changed.

## Dirty State Warnings

Always warn if any of these exist around the target:

- `git status --short` shows modified/untracked files.
- `*.bak*`, `*.save`, `.codex` files are present.
- target file already differs from git.
- target env/config contains secret-like keys.

## Forbidden Without Explicit Approval

- Editing env/compose/manifests/JAR/configs
- Restarting containers or pods
- Deploying compose/k8s changes
- Deleting backups
- Committing or pushing changes

## Verification

Pick the narrowest verification:

- container status and recent logs
- target endpoint health
- specific user flow smoke test
- image/env source comparison
- rollback command readiness

## Output Template

```md
Hotfix target: <server/file/service/env>
Risk: <blast radius>
Backup: <path or not needed>
Approved change: <summary>
Verification: <commands/results>
Backport note: <repo/file/task to make this permanent>
```

## References

Read `references/command-policy.md` before mutations.
Read `references/current-architecture.md` for server/repo layout.
