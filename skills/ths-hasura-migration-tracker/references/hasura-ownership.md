# Hasura Ownership Rules

Objects created from Hasura Console SQL are owned by the DB user configured on that Hasura source.

For <ORG_CODE>/<PLATFORM_NAME> main sources:

- expected migration role: `<MIGRATION_DB_ROLE>`
- staging source: `<STAGING_HASURA_SOURCE>`
- production source: `<PRODUCTION_HASURA_SOURCE>`

If a Hasura source uses a DB user other than `<MIGRATION_DB_ROLE>`, views/functions created in console become owned by that other user. Later migrations run as `<MIGRATION_DB_ROLE>` can fail on `CREATE OR REPLACE VIEW/FUNCTION` with `must be owner`.

Safe prevention:

- configure Hasura main source to connect as `<MIGRATION_DB_ROLE>`; or
- include `ALTER VIEW/FUNCTION ... OWNER TO <MIGRATION_DB_ROLE>` in any manual Hasura SQL; or
- avoid manual Hasura Console SQL for migration-owned schema and commit migrations instead.

Do not expose the source password when proving this. Use `pg_stat_activity` and metadata source usernames with password redaction.
