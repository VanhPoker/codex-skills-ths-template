---
name: ths-backup-hygiene
description: "Use to audit, classify, archive, or propose cleanup of <ORG_CODE>/<PLATFORM_NAME> backup files such as *.bak*, *.save, and .codex leftovers on the develop server or deploy repos. Always dry-run first, never delete without explicit approval, and never print secret values."
---

# <ORG_CODE> Backup Hygiene

## Purpose

Use when the user asks to understand, classify, reduce, archive, or clean backup clutter created by hotfixes, deploys, Codex sessions, or manual operations.

This skill is **audit-first**. It helps answer:

- Which backups exist and where?
- Which backups are critical, medium, or low risk?
- Which backups are duplicates or no longer tied to a runtime source?
- What can be archived or deleted safely after approval?

## Safety Defaults

- Start read-only.
- Do not print env/secret file contents.
- Do not delete backups without explicit approval.
- Prefer archive/move over delete.
- Do not clean production or DB/Keycloak/Hasura backups in the same command as dev backups.
- If unsure, classify as higher risk.

Read `references/backup-classification.md` before classification.
Read `references/command-policy.md` before any archive/delete command.

## Common Targets

- Develop server: `ssh <SSH_TARGET>`
- Deploy repo: `<REMOTE_DEPLOY_REPO_PATH>`
- Other runtime roots that may accumulate ad hoc backups:
  - `<OPTIONAL_RUNTIME_ROOT_1>`
  - `<OPTIONAL_RUNTIME_ROOT_2>`
- Local deploy repo: `<LOCAL_WORKSPACE_ROOT>/<LOCAL_DEPLOYMENT_REPO_NAME>`

## Required Workflow

1. Confirm scope: server/local, stack, service, and whether this is audit only or cleanup.
2. Inventory backup-like files:
   - `*.bak*`
   - `*.save`
   - paths containing `.codex`
   - old copied compose/env/JAR/theme files
3. For each item record only metadata:
   - path
   - original path guess
   - mtime
   - size
   - checksum if needed for duplicate detection
   - whether original file exists
   - whether path looks secret-bearing by filename only
4. Classify each backup as `critical`, `medium`, or `low`.
5. Produce a dry-run cleanup plan.
6. Ask for explicit approval before archive/delete.
7. If approved, archive first unless user explicitly asks to delete:
   - `/root/backups/archive/YYYY-MM/<relative-path>`
8. Produce a ledger/backport note.

## Classification Summary

- `critical`: production/staging, DB, Hasura metadata, Keycloak provider/theme, secrets, rollback for open incident.
- `medium`: dev/staging env or compose hotfix backup with clear source and recent runtime impact.
- `low`: duplicate checksum, failed attempt, stale file, wrong source, old backup already superseded by a committed source of truth.

## Dry-Run Output

Use this shape:

```md
Backup Audit: <scope>
Critical: <count>
Medium: <count>
Low: <count>

Recommended actions:
- Keep: <paths/reasons>
- Archive candidate: <paths/reasons>
- Delete candidate after archive grace: <paths/reasons>

Approval required for:
<exact archive/delete commands>
```

## Ledger

When archiving or deleting, write or append a short ledger entry if a project-local ledger exists or is safe to create:

```text
timestamp | action | risk | original | backup | archive_path | reason | operator
```

Do not put secret values in the ledger.

## Forbidden Without Explicit Approval

- `rm`, `find -delete`, `git clean`
- deleting or moving anything under production/staging
- deleting the only backup for a file edited in the last 14 days
- deleting Keycloak, Hasura, DB, migration, or secret backups
