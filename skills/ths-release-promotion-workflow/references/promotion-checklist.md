# <ORG_CODE> Promotion Checklist

Use this checklist before promoting from dev to staging or production.

## Read-Only Evidence

- PR/merge status when releasing new code.
- CI/build status and artifact image tag/digest.
- Source environment current image/commit.
- Target environment current image/commit.
- Declared image in Compose or k8s manifests.
- Runtime health for source and target.
- Logs since the last deploy window for target service.
- Git status/diff in deployment repo or manifest repo.
- Existing backups or hotfix leftovers for touched files.
- Env/config key differences without values.
- Build-time env sources and runtime ConfigMap/Secret/env sources.
- Overlap keys between build-time and runtime config, without values.
- Dependency readiness: DB, Redis, Hasura, Keycloak, storage, LiteLLM/model provider.

## Artifact Classification

Classify what is actually being promoted:

- image-only release;
- code release with PR/build/image;
- manifest-only release;
- env/config release;
- build-time/runtime config drift;
- DB migration;
- Hasura metadata tracking/permission;
- mixed release.

Mixed release needs an ordered plan. Do not deploy app code before confirming whether the DB migration is backward-compatible.

For code releases, do not treat a running dev container as sufficient proof. Tie the release to a commit and image tag/digest.

For services that copy `.env` during image build and also mount/inject runtime config, classify which keys are build-time, which keys are runtime, and whether a runtime change would actually affect the running app without rebuild.

## Approval Gates

Require explicit approval for:

- Docker Compose `up`, `pull`, `build`, `restart`;
- Kubernetes `apply`, `patch`, `delete`, `scale`, `rollout restart`;
- editing env, secrets, configmaps, compose files, or manifests;
- DB migration or `migrate force`;
- Hasura `replace_metadata`, table tracking, permission changes;
- hotfix edits on server.

Production approval should mention the environment and target service.

## Rollback Minimum

Before mutation, know at least one rollback route:

- previous image tag/digest;
- previous git commit/manifest revision;
- previous env/config backup path;
- rollback command;
- smoke test after rollback.

Do not create random backups for simple image deploys. Prefer git commit/image tag evidence. Create backups only for direct file/metadata edits.

## Post-Check Minimum

After deploy:

- runtime resource is ready;
- image/commit matches intended artifact;
- logs have no new startup errors;
- health endpoint or main route passes;
- dependent path passes when relevant;
- drift is documented.
