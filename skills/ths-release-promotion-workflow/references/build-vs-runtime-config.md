# <ORG_CODE> Build-Time vs Runtime Config Audit

Use this when a service copies `.env` during build and also uses runtime env, ConfigMaps, Secrets, or Compose env files.

## Goal

Identify whether config is cleanly separated or split across two sources of truth. Do not refactor during a normal deploy; report risk and ask for explicit approval before changing config architecture.

## Classify Config

Build-time config:

- copied into the build workspace before `docker build`;
- passed through Docker `ARG`;
- used by frontend bundlers such as Vite/Next static export;
- often includes names like `VITE_*`, `NEXT_PUBLIC_*`, `PUBLIC_*`.

Runtime config:

- injected by Docker Compose `env_file` or `environment`;
- injected by Kubernetes `env`, `envFrom`, `configMapRef`, or `secretRef`;
- read by backend processes after the container starts;
- may include non-public secrets and operational settings.

## Risk Rules

- Frontend public build config can be acceptable if it contains only public URLs/flags.
- Backend secrets should not be copied into images during build.
- If the same key appears in build-time `.env` and runtime ConfigMap/Secret, mark config drift risk.
- If a frontend static bundle uses `VITE_*` or `NEXT_PUBLIC_*`, runtime ConfigMap changes usually do not affect those values without rebuilding the image.
- If `.env` is copied from `<REMOTE_DEPLOY_REPO_PATH>/...` during CI, the build depends on server state and may not be reproducible from git alone.

## Audit Steps

1. Identify build-time env sources:
   - `.github/workflows/*`
   - Dockerfile `ARG`, `ENV`, `COPY .env`
   - build scripts in `package.json`, Makefile, or CI shell.
2. Identify runtime config sources:
   - Compose `env_file`, `environment`;
   - Kubernetes `env`, `envFrom`, `configMapRef`, `secretRef`;
   - local deploy repo and live runtime.
3. Compare names only:
   - build-only keys;
   - runtime-only keys;
   - overlap keys;
   - secret-like names in build-time sources.
4. Determine likely effective source:
   - frontend static public key: build-time image;
   - backend process env: runtime env;
   - SSR/server frontend: inspect framework and startup path.
5. Report whether this is:
   - clean separation;
   - acceptable temporary split;
   - config drift risk;
   - secret leakage risk;
   - refactor required.

## Output Snippet

```md
Config audit:
- build-time sources: <paths only>
- runtime sources: <ConfigMaps/Secrets/env files only>
- overlap keys: <names only>
- likely effective source: <build-time|runtime|mixed|unknown>
- risk: <none|drift|secret leakage|refactor needed>
- action: <no change during deploy|approval-gated refactor>
```

