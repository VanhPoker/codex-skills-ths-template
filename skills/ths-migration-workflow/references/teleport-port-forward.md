# Teleport And Port-Forward Reference

## Teleport

Start read-only:

```bash
tsh status
tsh kube ls
kubectl config current-context
```

Login if needed:

```bash
tsh kube login <KUBE_CLUSTER_NAME> --as=cluster-admin
```

Kube proxy if workflow requires it:

```bash
tsh proxy kube -p 8443
```

Keep long-running proxy sessions in a managed terminal session and close them after work unless user wants to keep them.

## Port-Forward

Check port first:

```bash
lsof -iTCP:5432 -sTCP:LISTEN
```

Default:

```bash
kubectl port-forward -n db svc/<DB_POOLER_SERVICE> 5432:5432
```

Alternate local port if occupied:

```bash
kubectl port-forward -n db svc/<DB_POOLER_SERVICE> 15432:5432
```

Report the chosen local port. Do not print DB credentials.

