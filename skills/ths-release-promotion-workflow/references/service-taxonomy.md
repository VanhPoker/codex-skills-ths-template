# <ORG_CODE> Service Taxonomy

Use this reference to normalize service names before deploy/promotion. This is a naming aid, not a complete inventory.

## Canonical Domains

- `frontend`: user-facing web apps.
- `backend`: core API services.
- `ai`: AI Tutor, slide/image generation, model gateway integrations.
- `data`: Hasura, DB, migration-related objects, metadata.
- `realtime`: Smart Class sync, websocket/Yjs style services.
- `content`: Question Bank, Slides, LMS/content services.
- `infra`: Redis, storage, Keycloak, LiteLLM, routing, observability.

## Common Canonical Names And Aliases

Always verify these from runtime/manifests before deploy.

- `frontend`
  - aliases: `fe`, `web`, site-specific frontend names.
- `backend`
  - aliases: `be`, `api`, `<BACKEND_SERVICE_ALIAS>`, `main-backend`.
- `backend-aitutor`
  - aliases: `backend_aitutor`, `aitutor-backend`.
- `ai-tutor-api`
  - aliases: `aitutor-api`, `ai-tutor-app`, `ai-tutor`.
- `hasura`
  - aliases: `hasura-graphql-engine`, `<DEV_HASURA_CONTAINER>`.
- `smart-class`
  - aliases: `smart-class-backend`, `smart-class-api`, `smart-class-frontend`.
- `question-bank`
  - aliases: `question-bank-api`, `question-bank-dev`.
- `slides`
  - aliases: `slides-api`, `slide-service`.
- `attendance`
  - aliases: `attendance-hub`, `diem-danh`.
- `keycloak`
  - aliases: `dang-nhap`, `auth`, `identity`.

## Environment Naming

Keep service identity and environment separate:

```md
service: backend-aitutor
environment: staging
container/deployment: <actual name from evidence>
```

Do not use names like `backend-dev` as canonical service names unless the runtime itself only exposes that name. Treat suffixes as environment hints.

## Naming Drift

Flag naming drift when:

- Compose service name differs from container name;
- image repo name differs from k8s deployment name;
- DNS host implies a different product than the target service;
- local manifest path and live deployment do not match;
- a user says a nickname such as "con ai tutor" but multiple runtime targets exist.

If drift exists but target remains obvious, continue with a warning. If drift could target the wrong service, stop before mutation and ask for confirmation.
