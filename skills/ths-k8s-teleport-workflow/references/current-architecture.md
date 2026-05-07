# <ORG_CODE> Current Operations Architecture

This reference documents the current architecture to work with it safely, not to refactor it.

## Local Workspace

- Workspace root: `<LOCAL_WORKSPACE_ROOT>`
- Main deployment repo: `<LOCAL_WORKSPACE_ROOT>/<LOCAL_DEPLOYMENT_REPO_NAME>`
- Common k8s roots:
  - `<LOCAL_DEPLOYMENT_REPO_NAME>/cloud/k8s/main/` for main cloud production-style manifests
  - `<LOCAL_DEPLOYMENT_REPO_NAME>/staging/cloud/main/` for staging cloud manifests
  - `<LOCAL_DEPLOYMENT_REPO_NAME>/k8s/main/` for additional main manifests

## Develop Server

- SSH target: `<SSH_TARGET>`
- Runtime/deploy repo: `<REMOTE_DEPLOY_REPO_PATH>`
- This server is a runtime/debug host in the current workflow.
- Do not assume this repo is clean. Always check `git status --short`.
- Known server stacks: `dev`, `staging`, `production`, `production-staging`, `hls`.

## Common Remote Files

- Compose files:
  - `dev/docker-compose.yml`
  - `staging/docker-compose.yml`
  - `production/docker-compose.yml`
  - `hls/docker-compose.yml`
- Env files usually live below `<stack>/envs/`.
- Existing backup patterns may include `.bak`, `.save`, and `.codex` files.

## Common Dependencies To Trace

- Datastores: Postgres, Redis, RabbitMQ, Elasticsearch.
- Platform services: Hasura, Keycloak, LiteLLM, Mailhog, unoserver.
- Storage/model dependencies: Cloudflare R2/S3-compatible storage, LiteLLM/model provider APIs.
- App services: frontend, backend, backend_aitutor, ai-tutor-api/app, Smart Class, LMS, Question Bank, Slide, Attendance Hub.

## Source Of Truth Caveat

Current reality has multiple sources: remote compose runtime, remote deploy repo, local k8s manifests, and live k8s. Skills must compare these sources and report drift instead of assuming one is correct.
