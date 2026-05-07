---
name: ths-release-promotion-workflow
description: "Use when the user asks to deploy or promote any <ORG_CODE>/<PLATFORM_NAME> school-platform service from dev to staging or production, including frontend, backend, AI Tutor, Smart Class, Question Bank, Slides, Hasura-adjacent services, Docker Compose stacks, or Kubernetes workloads. Standardizes service naming, source-of-truth discovery, preflight, approval gates, release execution, post-check, rollback, and follow-up tracking."
---

# <ORG_CODE> Release Promotion Workflow

## Purpose

Use this as the top-level workflow when the user says things like:

- "deploy service này từ dev lên staging"
- "đẩy bản mới lên production"
- "promote từ dev sang staging rồi production"
- "deploy bất cứ thứ gì mới"
- "release backend/frontend/AI Tutor/Smart Class/Question Bank/Slides"

This skill does not replace the lower-level deploy skills. It decides what is being released, maps the service correctly, then routes to the right execution workflow:

- Docker Compose: `$ths-compose-deploy-workflow`
- Kubernetes/Teleport: `$ths-k8s-teleport-workflow`
- image/env drift: `$ths-image-and-env-trace`
- DB migrations: `$ths-migration-workflow`
- Hasura metadata after migrations: `$ths-hasura-migration-tracker`
- urgent server edits: `$ths-hotfix-safety`

## Safety Defaults

- Read-only first.
- Never mutate dev, staging, production, env files, tags, manifests, DB, Hasura metadata, or runtime without explicit approval.
- Do not print secret values.
- Treat the current deployment architecture as fragmented; discover and report source-of-truth before acting.
- For production, staging must be verified first unless the user explicitly approves a production-only emergency path.
- Do not invent service names. Normalize names from evidence and report aliases.

Read `references/service-taxonomy.md` when naming or mapping services.
Read `references/promotion-checklist.md` before planning or executing a release.
Read `references/clean-release-contract.md` when a release involves new code, image tags, CI/builds, PRs, or keeping runtime clean.
Read `references/build-vs-runtime-config.md` when a service copies `.env` during build, uses ConfigMaps/Secrets at runtime, or may have build-time/runtime config overlap.

## Does This Require Deploy Refactor?

Not immediately. This workflow is designed to operate safely on the current fragmented architecture.

Refactor becomes necessary when one of these is true:

- the same service has multiple competing deploy paths with no clear source-of-truth;
- env/image tags are edited manually across environments;
- release state cannot be reconstructed from git commit, image tag, and runtime evidence;
- rollback depends on remembering ad hoc hotfixes;
- service names differ so much that automation frequently targets the wrong component.

Until then, use this skill to impose a release contract without changing architecture.

## Required Inputs

For every release, identify:

1. Service canonical name and aliases.
2. Environment path:
   - `dev -> staging`
   - `staging -> production`
   - `dev -> staging -> production`
   - one-off target only
3. Runtime:
   - Docker Compose on develop server
   - Kubernetes through Teleport
   - mixed
4. Artifact:
   - image tag/digest
   - git commit/branch
   - PR/merge state
   - build job/status
   - manifest change
   - env/config change
   - DB migration
   - Hasura metadata change
5. User-facing smoke test or health endpoint.
6. Config source classification:
   - build-time public config
   - runtime ConfigMap/Secret/env file
   - overlap keys and effective source

If any required input is missing, gather read-only evidence first. Ask only when choosing wrong could mutate the wrong service/environment.

## Service Promotion Map

Create this map before any deploy:

```md
Service: <canonical-name>
Aliases found: <container/deployment/repo/manifest names>
Domain: <frontend|backend|ai|data|realtime|content|infra>
Source repos: <repo paths/branches>
Deploy sources:
- dev: <compose/k8s path/runtime/current image>
- staging: <compose/k8s path/runtime/current image>
- production: <compose/k8s path/runtime/current image>
Dependencies: <db/redis/hasura/keycloak/storage/model provider/etc>
Release artifact: <commit/image/env/migration/metadata>
```

## Required Workflow

1. Classify release intent:
   - new code image
   - config/env update
   - manifest change
   - DB migration
   - Hasura metadata
   - hotfix/backport
2. For code releases, validate the clean release contract:
   - code is on a reviewed branch/PR or already merged to the agreed source branch;
   - build/CI produced an immutable image tag or digest;
   - the deploy target references that immutable artifact;
   - runtime will not be patched directly unless this is an approved hotfix.
3. Build the service promotion map.
4. Check source health:
   - source environment is running;
   - image/commit/tag is known;
   - no obvious runtime incident in source.
5. Compare target current state:
   - runtime image vs declared image;
   - manifest/compose/env source paths;
   - build-time env vs runtime ConfigMap/Secret sources;
   - overlapping config keys and likely effective source;
   - dirty git state and backups;
   - dependencies and routes.
6. Decide execution path:
   - Compose stack release -> use `$ths-compose-deploy-workflow`;
   - Kubernetes release -> use `$ths-k8s-teleport-workflow`;
   - DB migration included -> run `$ths-migration-workflow` before or after app deploy according to migration compatibility;
   - new migrated tables/views -> run `$ths-hasura-migration-tracker`;
   - server-side manual edit -> use `$ths-hotfix-safety`.
7. Prepare release plan:
   - exact commands;
   - expected changed resources;
   - rollback;
   - smoke tests;
   - risks and approval needed.
8. Approval gate:
   - staging mutation requires approval;
   - production mutation requires approval and staging evidence;
   - DB/Hasura mutations require explicit environment and action.
9. Execute in phases:
   - dev evidence;
   - staging deploy;
   - staging post-check;
   - production deploy;
   - production post-check.
10. Final report:
   - what changed;
   - where;
   - evidence;
   - rollback state;
   - residual risks.

## Clean Release Golden Path

Default to this path for normal code releases:

```md
feature/fix branch -> PR -> review/checks -> merge to develop/main release branch
-> CI build -> immutable image tag/digest
-> update deploy source-of-truth
-> deploy staging
-> smoke test and logs
-> approve production
-> deploy production with the same artifact
-> verify runtime image == declared image
```

Allowed shortcuts:

- staging can deploy from a dev branch/image only when clearly marked as a test release;
- production should not deploy mutable tags such as `latest`, `dev`, or ambiguous branch tags unless the current architecture leaves no alternative and the risk is stated;
- emergency hotfixes must use `$ths-hotfix-safety` and produce a backport note.

## Naming Rules

- Always report the canonical service name plus discovered aliases.
- Prefer names from runtime/deployment evidence over memory.
- Keep environment suffixes separate from service identity:
  - service: `backend`, env: `dev`
  - service: `backend-aitutor`, env: `production`
- Do not collapse distinct services just because names are similar:
  - `backend`
  - `backend_aitutor`
  - `ai-tutor-api`
  - `hasura`
  - `frontend`
- If names disagree across Compose, k8s, image repo, and DNS, mark as naming drift and stop before mutation unless target is still unambiguous.

## Promotion Decision Tree

- If only image tag changes: compare source/target images, verify target manifest/compose path, deploy target, post-check image and logs.
- If code changed but there is no PR/merge/build evidence: stop at release plan and ask whether to create/inspect PR, trigger build, or use an existing image tag.
- If env/config changes: diff keys only, do not print values, backup/rollback plan required.
- If a service copies `.env` at build and also uses runtime ConfigMap/Secret: audit overlap keys and effective source first; do not refactor during deploy unless explicitly approved.
- If DB migration changes: staging migration must pass before production; track Hasura metadata for new/changed objects.
- If route/ingress/istio changes: verify service selector, endpoints, VirtualService/Gateway, external URL.
- If source env is unhealthy: do not promote blindly; run `$ths-incident-triage`.
- If target current state already differs from declared state: report deploy drift first.
- If service identity is ambiguous: stop with a service map and ask for confirmation.

## Output Shape

```md
Release target: <service canonical name>
Path: <dev -> staging -> production>
Runtime: <compose|k8s|mixed>
Artifact: <image/commit/config/migration>
PR/build: <pr/merge/check/image tag evidence>
Service map: <aliases and deploy sources>
Config audit: <build-time sources, runtime sources, overlap/effective-source risks>
Preflight: <pass|warn|fail>
Approval required for: <exact mutations>
Rollback: <previous image/commit/command>
Post-check: <health/log/route checks>
Verdict: <ready|blocked|deployed|needs confirmation>
```
