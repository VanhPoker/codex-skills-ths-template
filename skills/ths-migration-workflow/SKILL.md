---
name: ths-migration-workflow
description: "Use when the user asks to run <ORG_CODE>/<PLATFORM_NAME> database migrations for staging or production through Teleport, kubectl port-forward, and repo migration scripts. Requires pulling latest develop code first, verifying scripts in package.json, and explicit approval before DB mutations."
---

# <ORG_CODE> Migration Workflow

## Purpose

Use when the user says things like:

- "chạy migration staging"
- "chạy migration production"
- "chạy giúp t migration staging và production"
- "migrate DB qua Teleport"

This workflow standardizes:

1. pull latest migration code from `develop`
2. Teleport login/kube proxy
3. Kubernetes context check
4. port-forward DB pooler
5. inspect `package.json` migration scripts
6. run migration command
7. verify migration status

## Safety Defaults

- DB migration is a mutation. Do not run migration scripts without explicit approval.
- Staging and production are separate phases; finish and verify staging before production.
- Never print database passwords, connection strings, tokens, or kube secrets.
- If a port-forward/proxy session is already running, inspect before starting another.
- Do not run rollback/down migrations unless explicitly requested.

Read `references/teleport-port-forward.md` for connection workflow.
Read `references/migration-safety.md` before running migrations.

## Known Commands

Windows-style command user provided:

```bash
tsh.exe kube login <KUBE_CLUSTER_NAME> --as=cluster-admin
tsh.exe proxy kube -p 8443
kubectl port-forward -n db svc/<DB_POOLER_SERVICE> 5432:5432
```

On macOS/Linux, use the available `tsh` binary path if needed. Check `tsh status` first.

## Required Workflow

1. Determine target environments:
   - `staging`
   - `production`
   - or both in sequence
2. Determine migration repo/package:
   - locate repo and `package.json`
   - inspect `git status --short`
   - fetch/pull latest `develop`
   - inspect migration scripts only by key names and commands, not secrets
   - validate migration directory before any Teleport/DB work:
     - no duplicate `.up.sql` versions
     - no duplicate `.down.sql` versions
     - no raw `.sql` files without `.up.sql` or `.down.sql`
     - if validation fails, stop before port-forward and report the offending files
3. Preflight Teleport:
   - `tsh status`
   - `tsh kube ls` if available
   - `tsh kube login <KUBE_CLUSTER_NAME> --as=cluster-admin`
   - start/confirm `tsh proxy kube -p 8443`
4. Preflight Kubernetes:
   - `kubectl config current-context`
   - `kubectl get ns db`
   - `kubectl -n db get svc <DB_POOLER_SERVICE>`
5. Port-forward:
   - check local port availability first
   - start `kubectl port-forward -n db svc/<DB_POOLER_SERVICE> 5432:5432`
   - if occupied, use an alternate local port and adjust migration env accordingly
6. Migration preflight:
   - run migration source validation before `migrate version`
   - inspect migration status/version if script exists
   - if database reports `(dirty)`, stop and report the exact dirty version; do not force automatically
   - inspect known Hasura/manual-SQL drift before running:
     - views that migrations replace should be owned by the migration role
     - triggers/functions that migrations create should not already conflict, or the migration must be idempotent
     - if drift exists, repair or force only with explicit environment/version approval
   - confirm target DB/database name without printing credentials
   - show exact migration command to run
7. Approval gate:
   - ask explicit approval before the first migration mutation
8. Execute:
   - run staging migration
   - verify status
   - only then ask/continue production if requested
9. Final report:
   - target env
   - repo commit
   - command names run
   - version before/after if available
   - verification
   - remaining risks

## OTP And Teleport Auth

The agent cannot bypass MFA/OTP. It may automate the login command, but the human must approve or enter OTP unless an approved enterprise non-interactive auth method exists.

Acceptable options:

- User enters OTP in terminal/browser prompt.
- User completes SSO/MFA flow opened by `tsh login`.
- A short-lived Teleport session is already active, confirmed by `tsh status`.
- A sanctioned machine identity/bot credential exists for CI-style migrations.

Do not ask the user to paste long-lived secrets or recovery codes into chat.

## Dirty Migration Handling

If `migrate version` returns `<version> (dirty)`:

1. Stop production if staging is dirty.
2. Inspect the failing migration file and error evidence.
3. Decide whether the failed migration is fully applied, partially applied, or not applied.
4. Propose one of:
   - patch migration to be idempotent and re-run after approved `force <previous-version>`;
   - approved `force <dirty-version>` only when evidence shows intended state already exists;
   - manual SQL repair with explicit approval.
5. Never run `migrate force` without explicit user approval naming the environment and version.

## Hasura SQL Ownership Drift

Objects created from Hasura Console SQL are owned by Hasura's database user. If migrations run with another role, later `CREATE OR REPLACE VIEW` can fail with `must be owner`.

Before production migrations that touch views/functions/triggers:

- query `pg_class`, `pg_proc`, and `pg_trigger` ownership for target object names;
- if owner differs from the migration role, use an approved DB owner/superuser repair such as `ALTER VIEW ... OWNER TO <migration-role>`;
- for future Hasura Console SQL, either run through the same DB role as migrations or include an explicit `ALTER ... OWNER TO <migration-role>` in the SQL block;
- prefer committed idempotent migrations over manual Hasura SQL for shared schema objects.

## Required Output

```md
Migration target: <staging|production|both>
Repo/commit: <path>@<sha>
Teleport: <status>
Port-forward: <local port -> svc/<DB_POOLER_SERVICE>:5432>
Scripts found: <script names>
Approval required for: <exact command>
Verification: <before/after/status>
```
