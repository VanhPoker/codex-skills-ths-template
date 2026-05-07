---
name: ths-open-prod-hasura-console
description: Open the <ORG_CODE>/<PLATFORM_NAME> production Hasura console locally on macOS for `<HASURA_ENDPOINT>`, using configured `HASURA_PROJECT_DIR` and `HASURA_SECRET_SOURCE`, installing the Hasura CLI when it is missing, launching a persistent Terminal session on the configured local port, and reporting the local URL. Use when the user asks to open Hasura production, launch the <ORG_CODE> Hasura console, or bring up a local Hasura console.
---

# <ORG_CODE> Prod Hasura Console

Use the bundled scripts to open a persistent local Hasura console for <ORG_CODE> production.

## Workflow

1. Confirm the user wants the <ORG_CODE> production Hasura console for `<HASURA_ENDPOINT>`.
2. Run `scripts/open_hasura_prod_console.sh` with escalated permissions because it launches Terminal.app.
3. If the script exits because `hasura` is missing, run `scripts/install_hasura_cli.sh` with escalated permissions, then rerun the open script.
4. Prefer the configured `HASURA_PORT` (default `9695`) unless the user asks for another local port.
5. Do not print the admin secret. Mention only the source file path when useful.
6. After launching, verify the local listener with `lsof -nP -iTCP:<HASURA_PORT> -sTCP:LISTEN` and report the URL.

## Scripts

- `scripts/open_hasura_prod_console.sh`: Validate `HASURA_ENDPOINT`, `HASURA_PROJECT_DIR`, and `HASURA_SECRET_SOURCE`, resolve the Hasura binary, and open a persistent Terminal session that runs `hasura console`.
- `scripts/install_hasura_cli.sh`: Download and install the macOS Hasura CLI into the standard local bin path when it is missing.

## Defaults

- Endpoint: `<HASURA_ENDPOINT>`
- Console port: `9695`
- API port: `9693`

## Overrides

- Set `HASURA_PROJECT_DIR` to the local Hasura project directory that contains `config.yaml`.
- Set `HASURA_SECRET_SOURCE` to a file that contains `HASURA_ADMIN_SECRET`.
- Set `HASURA_ENDPOINT` if the target GraphQL endpoint differs from the placeholder in this template.
- Set `HASURA_PORT` and `HASURA_API_PORT` if the defaults are occupied.
- Set `HASURA_BIN` or `HASURA_INSTALL_PATH` if the Hasura CLI should live in another location.
