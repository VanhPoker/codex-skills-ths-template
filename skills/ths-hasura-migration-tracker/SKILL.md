---
name: ths-hasura-migration-tracker
description: "Use after <ORG_CODE>/<PLATFORM_NAME> migrations to verify only the tables/views/functions/triggers touched by the current migration session, comparing their Hasura tracking against the live develop-server Hasura baseline. Produces evidence without printing secrets and works through SSH, Teleport, and port-forward."
---

# <ORG_CODE> Hasura Migration Tracker

## Purpose

Use after running staging/production migrations, or when the user asks:

- "track các bảng vừa chạy migration"
- "check metadata Hasura sau migration"
- "so sánh các bảng vừa migrate với Hasura dev"
- "bảng/view/function vừa migrate đã được track chưa"

This skill verifies both layers, but only for objects touched by the current migration session:

- **Postgres schema state**: tables, views, functions, triggers, owners, indexes, columns.
- **Hasura metadata state**: sources, tracked tables/views, relationships, permissions, actions/events when relevant.

## Safety Defaults

- Read-only by default.
- Do not print DB URLs, passwords, admin secrets, JWT secrets, or raw secret values.
- Use Teleport + port-forward only after confirming context.
- Do not call `replace_metadata`, `track_table`, `untrack_table`, SQL DDL, or permission changes without explicit approval.

Read `references/tracking-checklist.md` before a full audit.
Read `references/hasura-ownership.md` when ownership or Hasura Console SQL is involved.

## Strict Scope

Do **not** audit all Hasura metadata. Do **not** try to make staging/production globally identical to dev.

Only inspect objects touched by the migration session, derived from:

- migration files applied during this run;
- migration version range before/after;
- explicit object names from the user;
- error evidence from the migration run.

If the impacted object list is unclear, derive it from the applied migration files before querying metadata.

## Develop Hasura Baseline

Use live develop-server Hasura as the tracking baseline for impacted objects only:

- SSH target: `<SSH_TARGET>`
- Container: `<DEV_HASURA_CONTAINER>`
- Host port: `<DEV_HASURA_PORT>`
- Metadata/API endpoint from server: `http://127.0.0.1:<DEV_HASURA_PORT>`

Export or query dev metadata read-only. Redact admin secrets and DB URLs. Compare only the impacted tables/views and their relevant relationships/permissions.

## Inputs To Identify

1. Environment: `staging`, `production`, or both.
2. Migration source repo/commit, usually `<MIGRATION_REPO_NAME>` on `develop`.
3. Migration versions/files just applied in this session.
4. Target DB:
   - staging: `<STAGING_DB_NAME>`
   - production: `<PRODUCTION_DB_NAME>`
5. Hasura namespace/source:
   - develop baseline source from `<DEV_HASURA_CONTAINER>`
   - staging namespace `<STAGING_HASURA_NAMESPACE>`, source `<STAGING_HASURA_SOURCE>`
   - production namespace `<PRODUCTION_HASURA_NAMESPACE>`, source `<PRODUCTION_HASURA_SOURCE>`

## Required Workflow

1. Confirm migration version:
   - `migrate version` via the same DB port-forward.
2. Derive impacted objects from migration files applied in this session only:
   - tables/views/functions/triggers/indexes
   - use SQL parsing heuristics plus `rg` for `CREATE`, `ALTER`, `DROP`, `TRIGGER`, `FUNCTION`, `VIEW`, `TABLE`, `INDEX`.
3. Query Postgres catalog for impacted objects:
   - existence
   - owner
   - columns for tables/views
   - function signature/owner
   - trigger attached table/enabled state
   - index existence
4. Query live develop Hasura metadata baseline for impacted tables/views only:
   - tracked/untracked
   - object configuration/custom root fields
   - relationships involving impacted objects
   - role permissions for impacted objects
5. Query staging/production Hasura metadata for the same impacted objects only:
   - source DB user should be migration role `<MIGRATION_DB_ROLE>`
   - source exists and points to expected database
   - table/view tracking matches dev baseline when the object exists in target DB
   - permissions/relationships match dev baseline for impacted objects unless environment-specific differences are expected
   - for views, compare both missing and extra permissions; production/staging should not keep write permissions on report-style views when dev only exposes select permissions
6. Compare staging and production against develop baseline:
   - same migration version
   - same impacted object existence
   - same Hasura tracked state for impacted tables/views as dev
   - call out acceptable differences explicitly.
7. Report gaps with next safe action:
   - metadata tracking drift
   - owner drift
   - untracked table/view
   - missing or extra permission/relationship
   - insufficient evidence

## Kubernetes DB Primary Safety

CloudNativePG failover can move the primary while a migration/metadata session is running. Do not hardcode a DB pod name when reading catalog or `hdb_catalog.hdb_metadata`.

Resolve the current primary first:

```bash
kubectl -n db get pod \
  -l cnpg.io/cluster=<DB_CLUSTER_NAME>,cnpg.io/instanceRole=primary \
  -o jsonpath='{.items[0].metadata.name}'
```

If the cluster status is not fully ready, read-only verification can continue against the current primary, but metadata mutation should stay minimal and must fail closed with `allow_inconsistent_metadata: false`.

## View Metadata Normalization

When develop baseline tracks a newly migrated view, sync only that impacted view entry:

- create/track the missing view if absent;
- copy select permissions from develop for that view;
- remove extra insert/update/delete permissions from that view when develop does not have them;
- do not normalize unrelated base tables, even if their broader permissions differ across environments.

## Output Shape

```md
Migration Tracker: <staging|production|both>
Repo/commit: <path>@<sha>
Migration session: <versions/files considered>
DB versions: <staging/prod>
Develop baseline: <dev Hasura source/container>
Hasura sources: <source -> db user/db>

Impacted objects:
- <object>: DB=<ok/missing/owner drift>, dev Hasura=<tracked/untracked>, target Hasura=<match/drift/not required>

Verdict: <in sync | drift found | insufficient evidence>
Next safe action: <read-only or approval-gated fix>
```

## Mutation Gate

These require explicit approval:

- `ALTER ... OWNER`
- `CREATE/ALTER/DROP` SQL
- Hasura metadata `replace_metadata`
- tracking/untracking tables/views
- permission or relationship changes
