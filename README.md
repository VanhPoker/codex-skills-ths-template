# Codex THS Ops Skill Pack Template

This repo packages the custom Codex skills from one real ops workflow into a shareable template you can push to GitHub, fork, and adapt to your own environment.

It intentionally includes only the custom `ths-*` skills. Bundled/system skills from Codex are not copied here.

## What is inside

- `skills/`: 11 custom Codex skills for runtime inspection, deploy workflows, migrations, incident triage, backup hygiene, and Hasura support.
- `scripts/check-placeholders.sh`: list unresolved template placeholders that still need to be customized.
- `scripts/install-local.sh`: copy the finished skills into `~/.codex/skills`.

## Repo layout

```text
codex-skills-ths-template/
├── README.md
├── scripts/
│   ├── check-placeholders.sh
│   └── install-local.sh
└── skills/
    ├── ths-backup-hygiene/
    ├── ths-compose-deploy-workflow/
    ├── ths-develop-server-runtime/
    ├── ths-hasura-migration-tracker/
    ├── ths-hotfix-safety/
    ├── ths-image-and-env-trace/
    ├── ths-incident-triage/
    ├── ths-k8s-teleport-workflow/
    ├── ths-migration-workflow/
    ├── ths-open-prod-hasura-console/
    └── ths-ops-router/
```

## Quick start

1. Fork or clone this repo.
2. Replace the template placeholders in `skills/`.
3. Run:

```bash
./scripts/check-placeholders.sh
```

4. When no unresolved placeholders remain, install locally:

```bash
./scripts/install-local.sh
```

5. Restart Codex or reload skills in your environment if needed.

## Placeholders to replace

These tokens are intentionally left in the skill content so other teams can adapt the pack without digging through machine-specific hardcodes.

| Placeholder | Meaning |
| --- | --- |
| `<ORG_CODE>` | Short org or platform code shown in titles and prompts. |
| `<PLATFORM_NAME>` | Human-readable product/platform name. |
| `<SSH_TARGET>` | Runtime SSH target, for example `root@203.0.113.10`. |
| `<REMOTE_DEPLOY_REPO_PATH>` | Remote repo or runtime path that holds Compose/deploy files. |
| `<LOCAL_WORKSPACE_ROOT>` | Absolute path to the local workspace root on the operator machine. |
| `<LOCAL_DEPLOYMENT_REPO_NAME>` | Local deployment/manifests repo folder name inside the workspace. |
| `<KUBE_CLUSTER_NAME>` | Cluster name used with `tsh kube login`. |
| `<DB_POOLER_SERVICE>` | Kubernetes service name used for Postgres port-forward. |
| `<DB_CLUSTER_NAME>` | CloudNativePG cluster label used to find the primary pod. |
| `<DEV_HASURA_CONTAINER>` | Dev Hasura container name used as the read-only metadata baseline. |
| `<DEV_HASURA_PORT>` | Local or remote port used to reach the dev Hasura baseline. |
| `<MIGRATION_REPO_NAME>` | Repo that contains migration files. |
| `<MIGRATION_DB_ROLE>` | Database role that should own migration-managed objects. |
| `<STAGING_DB_NAME>` | Staging database name. |
| `<PRODUCTION_DB_NAME>` | Production database name. |
| `<STAGING_HASURA_NAMESPACE>` | Staging namespace where Hasura runs. |
| `<STAGING_HASURA_SOURCE>` | Staging Hasura source name. |
| `<PRODUCTION_HASURA_NAMESPACE>` | Production namespace where Hasura runs. |
| `<PRODUCTION_HASURA_SOURCE>` | Production Hasura source name. |
| `<HASURA_ENDPOINT>` | GraphQL endpoint used by the Hasura console helper skill. |
| `<HASURA_PORT>` | Local port for the Hasura console helper docs. |
| `<OPTIONAL_RUNTIME_ROOT_1>` | Optional extra runtime root that may accumulate hotfix/backup files. |
| `<OPTIONAL_RUNTIME_ROOT_2>` | Another optional runtime root if your estate has more than one. |
| `<BACKEND_SERVICE_ALIAS>` | A project-specific backend nickname that operators commonly use. |

## Special setup for the Hasura console skill

`skills/ths-open-prod-hasura-console/scripts/open_hasura_prod_console.sh` is now config-driven instead of assuming one repo layout. Before using it, set:

```bash
export HASURA_ENDPOINT="https://your-hasura.example.com"
export HASURA_PROJECT_DIR="/abs/path/to/your/hasura"
export HASURA_SECRET_SOURCE="/abs/path/to/file-containing-HASURA_ADMIN_SECRET"
```

Optional overrides:

```bash
export HASURA_PORT=9695
export HASURA_API_PORT=9693
export HASURA_BIN="/custom/path/to/hasura"
```

## Optional rename of the `ths-*` prefix

The current skill ids and folder names keep the original `ths-*` prefix so the pack stays close to the source material.

If you want to rename them:

1. Rename the skill folders.
2. Update each `name:` field in `SKILL.md`.
3. Update all `$ths-...` cross-skill references.
4. Update any `default_prompt` text in `agents/openai.yaml`.

Do that as one repo-wide search/replace so the routing links stay consistent.

## Suggested publishing flow

If you want this folder to be its own GitHub repo:

```bash
cd codex-skills-ths-template
git add .
git commit -m "Initial Codex skill pack template"
git branch -M main
git remote add origin git@github.com:YOUR_ORG/codex-skills-ths-template.git
git push -u origin main
```

## Notes

- These skills are written for Codex-style custom skill folders with `SKILL.md`, optional `agents/openai.yaml`, and optional `references/` or `scripts/`.
- The template keeps the original operational flavor, but the hardcoded hostnames, paths, and infra names were replaced with reusable placeholders.
- The Hasura console launcher was also fixed to export `HASURA_GRAPHQL_ADMIN_SECRET` before running `hasura console`.
