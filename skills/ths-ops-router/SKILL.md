---
name: ths-ops-router
description: "Use when a user asks about <ORG_CODE>/<PLATFORM_NAME> operations, release promotion from dev to staging/production, incident tracing, SSH runtime checks, Docker Compose deploys, Kubernetes/Teleport checks, image tag drift, env/config tracing, hotfix safety, backup hygiene, staging/production migrations, or Hasura metadata tracking after migrations. This router chooses the correct <ORG_CODE> skill and enforces read-only-first behavior for the current architecture."
---


# <ORG_CODE> Ops Router

## Purpose

Route <ORG_CODE>/<PLATFORM_NAME> operational requests into the right workflow before acting. Use this when the request mentions release promotion, deploy, SSH, Docker Compose, k8s, Teleport, image tags, env/config, logs, hotfixes, backups, migrations, Hasura metadata tracking, or asks why something is failing.

## First Classification

Before running commands, identify and state these fields when possible:

- Environment: `dev`, `staging`, `production`, `production-staging`, `hls`, or unknown.
- Runtime: Docker Compose on develop server, Kubernetes, local repo inspection, or mixed.
- Target: service, container, deployment, endpoint, user flow, or image tag.
- Intent: incident trace, image/env trace, release promotion, deploy preflight, deploy execution, hotfix, backup hygiene, migration, or architecture audit.
- Risk: read-only, potentially mutating, or destructive.

If the request is ambiguous, gather read-only evidence first. Ask a concise question only if environment or target cannot be inferred and choosing wrong could mutate the wrong system.

## Skill Routing

- Use `$ths-incident-triage` for: "why is this failing", "trace loi", 500s, broken user flow, dead service vs code bug, dependency checks.
- Use `$ths-release-promotion-workflow` for: deploying/promoting a school-platform service from dev to staging or production, especially when the service path may be Compose, k8s, image, env, migration, or mixed.
- Use `$ths-develop-server-runtime` for: `ssh <SSH_TARGET>`, Docker containers, compose runtime, remote repo state.
- Use `$ths-image-and-env-trace` for: running image vs declared image, image tag drift, env/config source comparison.
- Use `$ths-compose-deploy-workflow` for: Docker Compose deploy/preflight on `dev`, `staging`, `production`, `production-staging`, or `hls` stacks.
- Use `$ths-k8s-teleport-workflow` for: `tsh`, `kubectl`, pods, deployments, services, Istio, ConfigMaps, rollout checks.
- Use `$ths-hotfix-safety` for: urgent server-side edits, temporary patches, backups, and backport notes.
- Use `$ths-backup-hygiene` for: backup audit, critical/medium/low classification, archive planning, cleanup dry-runs.
- Use `$ths-migration-workflow` plus `$ths-k8s-teleport-workflow` for: staging/production DB migrations through Teleport, kube proxy, port-forward, and package migration scripts.
- Use `$ths-hasura-migration-tracker` for: verifying DB objects, owners, and Hasura metadata tracking after migrations, including staging vs production drift checks.

## Hard Rules

- Default to read-only first.
- Do not run restart/up/down/apply/patch/delete/edit commands without explicit confirmation.
- Do not print secret values from env files, ConfigMaps, Secrets, logs, shell history, or manifests.
- Treat `<SSH_TARGET>:<REMOTE_DEPLOY_REPO_PATH>` as dirty until proven otherwise.
- Always separate evidence from inference.

## Output Shape

End with:

```md
Verdict: <short classification or next workflow>
Evidence: <commands/files inspected, no secrets>
Risk: <read-only/mutate/prod risk>
Next safe action: <one or two concrete steps>
```

## References

Read `references/command-policy.md` when command safety matters.
Read `references/current-architecture.md` when mapping service locations.
