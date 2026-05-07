---
name: ths-image-and-env-trace
description: "Use to trace which image is actually running, which image is declared in Docker Compose or Kubernetes manifests, where env/config comes from, and whether there is drift between runtime, remote deployment repo, and local <LOCAL_DEPLOYMENT_REPO_NAME>. Never print secret values."
---


# <ORG_CODE> Image and Env Trace

## Purpose

Determine whether a failure or deploy confusion is caused by image drift, env/config drift, missing env files, mismatched variable names, or wrong source of truth.

## Compare These Sources

1. Running runtime:
   - Docker on `<SSH_TARGET>`: container image, env file references through compose, published ports.
   - Kubernetes: pod/deployment image, envFrom, configMapRef, secretRef, rollout revision.
2. Remote deploy repo:
   - `<REMOTE_DEPLOY_REPO_PATH>/<stack>/docker-compose.yml`
   - `<REMOTE_DEPLOY_REPO_PATH>/<stack>/envs/...`
3. Local k8s manifests:
   - `<LOCAL_WORKSPACE_ROOT>/<LOCAL_DEPLOYMENT_REPO_NAME>/cloud/k8s/main/...`
   - `<LOCAL_WORKSPACE_ROOT>/<LOCAL_DEPLOYMENT_REPO_NAME>/staging/cloud/main/...`
   - `<LOCAL_WORKSPACE_ROOT>/<LOCAL_DEPLOYMENT_REPO_NAME>/k8s/main/...`
4. Build-time config:
   - `.github/workflows/*` commands that copy `.env` or pass Docker build args.
   - Dockerfile `ARG`, `ENV`, and `COPY .env` behavior.
   - frontend build scripts that bake public env into the bundle.

## Secret Policy

Never print env values. For env files, report only:

- file path
- variable names
- count of variables
- missing/extra names between environments
- whether a variable looks secret by name, without value

Sensitive name patterns include: `KEY`, `SECRET`, `TOKEN`, `PASSWORD`, `PASS`, `COOKIE`, `CREDENTIAL`, `PRIVATE`, `ADMIN_SECRET`, `ACCESS_KEY`.

## Trace Checklist

- Running image tag vs compose declared image.
- Running image tag vs local k8s manifest image.
- Service/container/deployment names are aligned or mismatched.
- Env source exists: `env_file`, `envFrom`, `configMapRef`, `secretRef`.
- Build-time env source exists: CI copies `.env`, Docker build args, Dockerfile env/arg.
- Build-time env keys overlap runtime ConfigMap/Secret/env file keys.
- Effective source is likely build-time vs runtime for frontend/backend.
- Env variable names differ between dev/staging/production.
- Secret-like values are stored in plain ConfigMap or inline env; report as risk without printing value.
- Image tag format: immutable commit tag vs mutable `latest`/`dev`/floating tag.

## Build-Time vs Runtime Config

When both build-time `.env` and runtime ConfigMap/Secret/env sources exist:

- compare variable names only;
- never print values;
- classify likely effective source:
  - frontend static `VITE_*`, `NEXT_PUBLIC_*`, `PUBLIC_*`: usually build-time;
  - backend process env: usually runtime;
  - SSR/server frontend: inspect startup path before concluding;
- report overlap keys as config drift risk;
- report secret-like names in build-time sources as secret leakage risk;
- do not refactor config sources unless explicitly requested.

## Useful Read-Only Patterns

Remote image list:

```bash
ssh <SSH_TARGET> 'docker ps --format "{{.Names}} {{.Image}}"'
```

Remote compose declarations without env values:

```bash
ssh <SSH_TARGET> 'cd <REMOTE_DEPLOY_REPO_PATH> && grep -RniE "image:|container_name:|env_file:" dev staging production production-staging hls 2>/dev/null'
```

Local k8s declarations:

```bash
rg -n "image:|envFrom:|configMapRef:|secretRef:|- name:" <LOCAL_WORKSPACE_ROOT>/<LOCAL_DEPLOYMENT_REPO_NAME>/cloud/k8s/main <LOCAL_WORKSPACE_ROOT>/<LOCAL_DEPLOYMENT_REPO_NAME>/staging/cloud/main
```

## Output Template

```md
Target: <service/env>
Image state:
- running: <image or unknown>
- declared compose: <image or unknown>
- declared k8s: <image or unknown>
Env/config state:
- sources: <paths/ConfigMaps/Secrets only>
- drift: <missing/extra var names, no values>
- build vs runtime: <build-time sources, runtime sources, overlap keys, effective source>
Verdict: <match/drift/risk/insufficient evidence>
Next safe action: <read-only check or approval-gated fix>
```

## References

Read `references/current-architecture.md` for source locations.
Read `references/command-policy.md` for command safety.
For deeper release config classification, read `../ths-release-promotion-workflow/references/build-vs-runtime-config.md`.
