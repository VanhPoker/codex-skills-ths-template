---
name: ths-k8s-teleport-workflow
description: "Use for <ORG_CODE> Kubernetes and Teleport work: tsh login/status, kube context, namespaces, deployments, pods, logs, services, Istio, ConfigMaps, rollout status, and approval-gated kubectl apply/patch/delete/restart workflows."
---


# <ORG_CODE> K8s Teleport Workflow

## Purpose

Safely inspect and operate <ORG_CODE> Kubernetes through Teleport. This skill is read-only first and must confirm context before any mutation.

## Context Checks First

Run/read before target checks when relevant:

```bash
tsh status
kubectl config current-context
kubectl get ns
```

State the cluster/context/namespace in the response.

## Read-Only Checks

Use targeted read-only commands:

```bash
kubectl -n <namespace> get deploy,po,svc
kubectl -n <namespace> describe deploy/<name>
kubectl -n <namespace> get events --sort-by=.lastTimestamp
kubectl -n <namespace> logs deploy/<name> --since=30m --tail=300
kubectl -n <namespace> rollout status deploy/<name>
kubectl -n <namespace> get virtualservice,gateway,destinationrule
kubectl -n <namespace> get configmap <name> -o yaml
```

When reading ConfigMaps, do not print secret-like values. Summarize keys and risks.

## Manifest Locations

Local manifests commonly live under:

- `<LOCAL_DEPLOYMENT_REPO_NAME>/cloud/k8s/main/`
- `<LOCAL_DEPLOYMENT_REPO_NAME>/staging/cloud/main/`
- `<LOCAL_DEPLOYMENT_REPO_NAME>/k8s/main/`

Compare live k8s state with local manifest before proposing changes.

## Mutations Require Confirmation

Never run without explicit confirmation:

- `kubectl apply`, `replace`, `patch`, `delete`, `scale`
- `kubectl rollout restart`, `undo`
- Helm install/upgrade/uninstall
- secret/configmap edits
- namespace or RBAC changes

For production, include exact namespace, resource, manifest path, diff summary, expected rollout, smoke test, and rollback.

## Output Template

```md
Cluster/context: <context>
Namespace: <namespace>
Target: <deployment/service/route>
Current state: <ready/restarts/image/events summary>
Evidence: <commands and findings>
Manifest comparison: <match/drift/not checked>
Next safe action: <read-only or approval-gated command>
```

## References

Read `references/command-policy.md` for command safety.
Read `references/current-architecture.md` for local manifest roots.
