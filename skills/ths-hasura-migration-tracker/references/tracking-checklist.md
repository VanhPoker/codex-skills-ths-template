# Migration Tracking Checklist

## Session Scope First

Before querying Hasura, build the impacted object set from the current migration session only:

- versions applied between `version-before` and `version-after`
- migration files touched during this run
- explicit object names from migration logs/errors

Do not compare or track unrelated Hasura metadata.

## Postgres Catalog Checks

Use catalog queries, not app assumptions:

- tables/views: `pg_class` + `pg_namespace`
- columns: `information_schema.columns`
- owners: `pg_get_userbyid(relowner)` and `pg_get_userbyid(proowner)`
- functions: `pg_proc`
- triggers: `pg_trigger`
- indexes: `pg_indexes`
- migration version: schema migration table via `migrate version`

Report owner names and object names, never credentials.

## Hasura Metadata Checks

Export metadata or read `hdb_catalog.hdb_metadata` with secrets redacted.

For impacted tables/views only, compare live develop-server Hasura baseline to staging/production:

- source name
- source DB user/database, redacted
- `tables` entries for impacted tables/views
- object configuration/custom root fields
- select/insert/update/delete permissions when app queries depend on them
- relationships for objects used by GraphQL queries
- actions/events if migration changed supporting tables

Develop baseline:

- server: `ssh <SSH_TARGET>`
- container: `<DEV_HASURA_CONTAINER>`
- endpoint from server: `http://127.0.0.1:<DEV_HASURA_PORT>`
- compare only impacted object metadata, not whole metadata equality

## Drift Classes

- `owner drift`: object exists but owner is not migration role.
- `tracking drift`: object exists in DB but missing from Hasura source metadata.
- `permission drift`: tracked object exists but role permissions differ across envs.
- `relationship drift`: table tracked but relationship missing/different.
- `source-user drift`: Hasura source uses a DB user different from migration role.
