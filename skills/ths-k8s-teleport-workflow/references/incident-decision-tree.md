# <ORG_CODE> Incident Decision Tree

## Quick Path

1. What broke? Capture endpoint, UI flow, error, environment, time window.
2. What receives the request first? Identify frontend/backend/API/route.
3. Is the runtime alive?
   - Docker: running, health, restarts, recent exits.
   - K8s: ready, restarts, events, rollout.
4. Do logs show app exception, dependency timeout, auth/config error, or no request reached service?
5. Is image drift present? Compare running image vs compose/k8s declared image.
6. Is env/config drift present? Compare key names and sources only.
7. Is dependency alive? DB, Redis, Hasura, storage, LiteLLM/model provider, other backend.
8. Is route/network broken? port mapping, Docker network, Service, Istio, DNS, proxy.
9. Conclude with category and confidence.

## Interpretation Hints

- Restart loops usually mean infra/config/dependency startup failure, not frontend bug.
- 500 with stack trace usually points to code or missing env/dependency. Use message content to separate.
- 502/503 often points to route/upstream unavailable.
- Timeout can be network, dependency saturation, DNS, firewall, or slow downstream.
- Auth errors often come from env/config/secret mismatch.
- One environment failing while another works usually means image/env/data/route drift.

## Minimum Verdict

Always choose one:

- `infra_down`
- `dependency_down`
- `config_env_drift`
- `deploy_image_mismatch`
- `network_route`
- `code_exception`
- `insufficient_evidence`
