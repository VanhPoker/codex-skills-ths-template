# Migration Safety

## Preflight

- Confirm environment and database.
- Confirm repo branch and commit.
- Pull latest `develop` before migration when requested.
- Inspect `package.json` scripts for migration command names.
- Validate migration source before connecting to DB:
  - each version has at most one `.up.sql`
  - each version has at most one `.down.sql`
  - no migration files use plain `.sql` without `.up.sql`/`.down.sql`
  - stop if duplicate versions exist; do not run production after a staging source-validation failure
- Check migration status/version if a script exists.
- Confirm DB connectivity through port-forward.
- Identify rollback posture: whether down migration exists and whether it is safe.
- For migrations replacing views/functions/triggers, inspect existing object ownership and conflicts before `up`.

## Approval Required

These are DB mutations:

- `npm run migrate`
- `yarn migrate`
- `pnpm migrate`
- `npx prisma migrate deploy`
- `drizzle-kit migrate`
- `typeorm migration:run`
- `migrate up`
- any custom script that applies SQL

## Production Rules

- Run staging first when both are requested.
- Do not continue to production if staging fails.
- Do not continue to production if staging is dirty.
- Verify production target separately.
- Never run `down`, `force`, or manual SQL unless explicitly approved.

## Dirty State Rules

- Treat `<version> (dirty)` as a stop condition.
- Inspect the failed migration and database object evidence before proposing recovery.
- `migrate force` is allowed only with explicit approval naming environment and target version.
- Prefer idempotent migration patches for future runs, but do not mutate production with a locally patched migration unless the user accepts that source drift.

## Hasura SQL Ownership

- SQL run from Hasura Console creates objects owned by Hasura's configured DB user.
- If migrations run as `<MIGRATION_DB_ROLE>`, objects later replaced by migrations must be owned by `<MIGRATION_DB_ROLE>` or altered by a DB owner/superuser first.
- To make Hasura SQL produce the right ownership, either configure Hasura to connect with the migration role or include explicit `ALTER VIEW/FUNCTION ... OWNER TO <MIGRATION_DB_ROLE>` statements after creation.
- Do not rely on ad hoc Hasura SQL for migration-owned schema unless the ownership is documented and repaired.

## Final Evidence

Collect:

- command name, not secret env
- exit code
- migration version before/after if available
- logs around migration success/failure
- DB endpoint path as logical target, not credentials
