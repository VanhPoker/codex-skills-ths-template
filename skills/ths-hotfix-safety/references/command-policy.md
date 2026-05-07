# <ORG_CODE> Command Safety Policy

## Default

Start read-only. Mutating commands require explicit user confirmation, especially on production, remote SSH, Docker Compose, Kubernetes, env files, secrets, and deploy manifests.

## Read-Only Examples

- `pwd`, `ls`, `find`, `rg`, `grep`, `sed -n` for non-secret files
- `git status --short`, `git diff --stat`, `git log --oneline`
- `docker ps`, `docker inspect`, `docker logs`, `docker compose ps`, `docker compose config --services`
- `kubectl get`, `kubectl describe`, `kubectl logs`, `kubectl rollout status`, `kubectl config current-context`, `tsh status`
- HTTP `GET`/`HEAD` health checks when safe

## Approval-Gated Examples

- File edits, env edits, manifest edits, JAR replacement
- `docker compose up/down/restart/pull/build`
- `docker restart/stop/rm`
- `kubectl apply/patch/delete/scale/replace/rollout restart/rollout undo`
- Helm install/upgrade/uninstall
- Database migrations or data changes
- Secret reads that reveal values

## Secret Handling

Never print secret values. Do not copy secret values into final answers, knowledge-base notes, logs, issue comments, or skill output.

Report only:

- path/resource name
- variable key names
- whether a key is present/missing
- whether a value is likely secret by name
- risk that secret-like data is in ConfigMap/plain env

## Evidence Discipline

Separate facts from inference:

- Fact: command output showed container `X` is restarting.
- Inference: likely startup config/dependency issue.
- Missing evidence: exact request timestamp not provided.
