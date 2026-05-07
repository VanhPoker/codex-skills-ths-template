---
name: ths-develop-server-runtime
description: "Use for read-only runtime inspection on the <ORG_CODE> develop server at ssh <SSH_TARGET>, especially Docker Compose containers, running images, logs, ports, health, and the remote deployment repo <REMOTE_DEPLOY_REPO_PATH>. Do not restart, edit, or deploy unless explicitly confirmed."
---


# <ORG_CODE> Develop Server Runtime

## Fixed Context

- SSH target: `<SSH_TARGET>`
- Remote deploy repo: `<REMOTE_DEPLOY_REPO_PATH>`
- Known stacks: `dev`, `staging`, `production`, `production-staging`, `hls`
- Treat the remote repo as potentially dirty and manually hotfixed.

## Read-Only First Commands

Safe discovery examples:

```bash
ssh <SSH_TARGET> 'docker ps --format "table {{.Names}}	{{.Image}}	{{.Status}}	{{.Ports}}"'
ssh <SSH_TARGET> 'cd <REMOTE_DEPLOY_REPO_PATH> && git status --short && git diff --stat'
ssh <SSH_TARGET> 'cd <REMOTE_DEPLOY_REPO_PATH>/dev && docker compose ps'
ssh <SSH_TARGET> 'docker inspect <container> --format "{{json .State}}"'
ssh <SSH_TARGET> 'docker logs --since 30m --tail 300 <container>'
```

Use short log windows first. Expand only when needed.

## Runtime Inspection Checklist

- Is the target container present?
- Is it `Up`, healthy, restarting, or exited?
- Which image tag is running?
- Which ports are published?
- Which compose project owns it?
- Do recent logs show startup failure, dependency failure, panic/exception, or request-specific errors?
- Does remote repo contain dirty changes relevant to this service?

## Remote Repo Safety

Before considering any deploy/hotfix, inspect:

```bash
ssh <SSH_TARGET> 'cd <REMOTE_DEPLOY_REPO_PATH> && git status --short'
ssh <SSH_TARGET> 'cd <REMOTE_DEPLOY_REPO_PATH> && find . -maxdepth 4 -type f \( -name "*.bak*" -o -name "*.save" -o -name "*.codex" \) -print'
```

Mention dirty files and backups, but do not delete them.

## Forbidden Without Confirmation

- `docker restart`, `docker stop`, `docker rm`
- `docker compose up`, `down`, `restart`, `pull`, `build`
- Editing env, compose, JAR, or config files
- Removing backup files
- Reading or printing secret values from env files

## Output Template

```md
Runtime: <SSH_TARGET> / <stack or container>
Current state: <container/image/status/port summary>
Evidence: <commands run and findings>
Risk notes: <dirty repo/backups/secret caveats>
Next safe action: <trace/deploy/hotfix workflow>
```

## References

Read `references/current-architecture.md` for known stack layout.
Read `references/command-policy.md` for safe command boundaries.
