# Backup Hygiene Command Policy

## Read-Only

- `find`, `ls -l`, `stat`
- `sha256sum`/`shasum`
- `git status --short`, `git diff --stat`
- `grep` only for filenames or key names, never secret values

## Approval-Gated

- `mv`, `rsync --remove-source-files`
- `rm`, `find -delete`
- creating archive directories outside existing project folders
- editing a ledger file

## Preferred Archive Path

```text
/root/backups/archive/YYYY-MM/<source-root-relative-path>
```

Preserve relative path to make restore obvious.

