---
name: ths-incident-triage
description: "Use when a user asks why a <ORG_CODE>/<PLATFORM_NAME> flow is broken, whether the cause is a dead service/container/pod, image mismatch, env/config drift, dependency outage, network/route problem, or code/runtime exception. Produces evidence-backed root-cause triage without mutating systems by default."
---


# <ORG_CODE> Incident Triage

## Purpose

Answer practical questions like: "Trace giúp tôi lỗi này, do service nào chết hay do code?" This skill turns a vague failure into an evidence-backed verdict.

## Required Triage Flow

1. Capture symptom: endpoint, UI flow, error text/status, environment, approximate time window, and expected behavior.
2. Identify entrypoint: frontend route, backend API, AI service, storage call, Hasura query, or k8s/compose route.
3. Check runtime health:
   - Docker Compose: container status, restarts, health, recent exits.
   - Kubernetes: pod phase, ready count, restarts, events, rollout status.
4. Check logs in the failure window. Prefer targeted logs for the likely service and its nearest dependency.
5. Walk dependency chain. Common <ORG_CODE> chain examples:
   - frontend -> backend -> DB/Redis/Hasura/storage
   - frontend -> backend-ai-tutor -> ai-tutor-api -> LiteLLM/model provider/storage/unoserver
   - Smart Class frontend -> Smart Class backend -> Postgres/Redis/object storage/realtime sync
6. Compare running image with declared image before calling it a code bug.
7. Compare env/config sources by variable names and file paths only. Never print values.
8. Classify the result.

## Verdict Categories

- `infra_down`: container/pod/service is stopped, crash-looping, unhealthy, or unreachable.
- `dependency_down`: main service is alive but DB/Redis/Hasura/storage/model provider/another service is failing.
- `config_env_drift`: env/config/secret source is missing, wrong, or differs across environments.
- `deploy_image_mismatch`: running image/tag differs from intended compose/k8s manifest.
- `network_route`: port, Docker network, service, ingress, Istio, DNS, or proxy route is broken.
- `code_exception`: logs show application panic/exception/stack trace consistent with code behavior.
- `insufficient_evidence`: evidence is not enough; state exactly what is missing.

## Decision Tree

- If container/pod is not running or restarts repeatedly, prioritize `infra_down`, config, or dependency startup failure.
- If runtime is healthy but endpoint fails, inspect route, port mapping, service/ingress/Istio, then application logs.
- If logs show panic/exception, classify as `code_exception` unless message clearly points to missing env/dependency.
- If service logs show connection refused, timeout, auth failure, DNS error, or 5xx from downstream, trace dependency.
- If only one environment fails, compare image/env/route/data dependency across environments.
- If running image differs from manifest or expected tag, report drift before blaming code.

## Evidence Guidelines

Use `$ths-develop-server-runtime` for SSH/Docker evidence.
Use `$ths-k8s-teleport-workflow` for Kubernetes evidence.
Use `$ths-image-and-env-trace` for image/env drift.

Do not mutate anything during triage unless the user explicitly asks and confirms.

## Output Template

```md
Verdict: <category> - <one sentence>
Confidence: <high/medium/low>
Evidence:
- <command/file/source>: <finding>
Reasoning:
- <why this points to the verdict>
Ruled out:
- <checks that were healthy or not implicated>
Next safe action:
- <read-only next step or approval-gated fix>
```

## References

Read `references/incident-decision-tree.md` for a compact checklist.
Read `references/current-architecture.md` when mapping service dependencies.
Read `references/command-policy.md` before running commands.
