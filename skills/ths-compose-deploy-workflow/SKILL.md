---
name: ths-compose-deploy-workflow
description: "Use for Docker Compose deploy planning or execution on the current <ORG_CODE> develop server architecture, including dev, staging, production, production-staging, and hls stacks under <REMOTE_DEPLOY_REPO_PATH>. Performs preflight, approval gate, deploy command, post-check, and rollback notes."
---


# <ORG_CODE> Compose Deploy Workflow

## Scope

Use this for Docker Compose stacks on `<SSH_TARGET>:<REMOTE_DEPLOY_REPO_PATH>`:

- `dev`
- `staging`
- `production`
- `production-staging`
- `hls`

Do not use this for Kubernetes deploys; use `$ths-k8s-teleport-workflow`.

## Preflight Required

Before any deploy command:

1. Confirm target stack and service.
2. Inspect remote git state: branch, status, diff stat, recent commits.
3. Inspect existing backups and Codex leftovers for touched files.
4. Compare intended image/env with currently running container.
5. Check compose config shape without printing env values.
6. Prepare exact command, expected changed containers, rollback command, and post-check.
7. Ask for explicit confirmation before mutation.

## Approval-Gated Commands

These require explicit user confirmation:

```bash
docker compose up -d --remove-orphans
docker compose up -d <service>
docker compose restart <service>
docker compose pull <service>
docker compose build <service>
```

Also approval-gated: editing env files, compose files, JARs, configs, or deleting backups.

## Backup Policy

If a server-side edit is explicitly requested, use `$ths-hotfix-safety`.

For deploy without edits, do not create random backup files. Prefer git diff, image tag, and rollback command. Existing `.bak`, `.save`, `.codex` files should be reported, not removed.

## Post-Deploy Checks

After approved deploy:

- `docker compose ps`
- `docker ps` image/status for target containers
- `docker logs --since <deploy time> --tail 300 <container>`
- service health endpoint if known
- compare intended image vs running image
- note any orphaned/restarted/unhealthy containers

## Rollback Notes

Always state rollback before deploy:

- previous image tag or compose revision
- command to restore previous image/revision
- config/env files touched
- verification command after rollback

## Output Template

```md
Preflight: <pass/warn/fail>
Target: <stack/service>
Current image: <image>
Intended image: <image>
Dirty state: <summary>
Approval required for: <exact command>
Rollback plan: <specific previous state>
Post-check plan: <commands and expected result>
```

## References

Read `references/command-policy.md` before command execution.
Read `references/current-architecture.md` for stack layout.
