# Backup Classification Rules

## Critical

Keep and review manually.

- Path includes `production`, `production-staging`, or cloud/k8s production roots.
- File relates to DB migrations, Hasura metadata, Keycloak providers/themes, secrets, certs, or credentials.
- Backup is the only rollback for an unresolved incident.
- Backup was created before changing runtime behavior of a shared service.
- Backup cannot be compared because original is missing and impact is unknown.

Default retention: 30-90 days, or until the change is committed/tagged and incident is closed.

## Medium

Keep briefly, archive after verification.

- Dev/staging env or compose backup with clear source.
- Hotfix backup created by Codex with a specific reason and timestamp.
- Backup needed for quick rollback but the service is already healthy.
- Backup source has been backported but not yet observed stable for a few days.

Default retention: 7-14 days.

## Low

Archive/delete candidates after approval.

- Duplicate content checksum.
- Backup from a failed attempt where runtime was restored.
- Backup belongs to a wrong source of truth.
- Backup is stale and has a newer backup for the same original file.
- `.save` or `.bak_codex_*` without active runtime dependency and older than the retention window.

Default retention: 1-3 days before archive; delete only after explicit approval.

## Metadata To Collect

Safe:

- path
- size
- mtime
- sha256 checksum
- whether original exists
- git tracked/untracked status
- reason inferred from filename

Unsafe:

- secret/env values
- private keys
- tokens
- DB passwords
- admin secrets

