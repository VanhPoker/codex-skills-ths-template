# <ORG_CODE> Clean Release Contract

Use this reference when deploying code changes and when the user wants runtime to stay clean.

## Goal

Production and staging should be reconstructable from:

- git commit/PR;
- CI/build result;
- immutable image tag or digest;
- deploy source-of-truth;
- runtime evidence.

Runtime should not become the source-of-truth.

## Normal Code Release

1. Confirm source repo and branch.
2. Confirm PR exists or decide whether one must be created.
3. Confirm checks/build status.
4. Confirm merge target:
   - usually `develop` for staging/dev promotion;
   - agreed release/main branch for production if the repo uses one.
5. Confirm CI produced an image tag/digest.
6. Confirm deploy repo or k8s manifest references the exact artifact.
7. Deploy staging first.
8. Smoke test staging.
9. Deploy production with the same artifact unless a production-specific artifact is intentionally built.
10. Verify runtime image equals declared image.

## Artifact Rules

Prefer immutable artifacts:

- image digest: `repo@sha256:<digest>`;
- commit-derived tag;
- semantic/release tag tied to a commit.

Avoid mutable or ambiguous tags for production:

- `latest`;
- `dev`;
- raw branch names that are overwritten;
- local images built directly on a server.

If the current system uses mutable tags, report the risk and capture the digest currently resolved by runtime.

## Source-Of-Truth Rules

The source-of-truth should be one of:

- app repo commit plus CI build artifact;
- deployment repo commit;
- k8s manifest commit;
- approved metadata/migration commit.

Do not treat manual changes inside running containers, edited env files, or ad hoc server backups as clean release state. Those are hotfixes and need backport notes.

## Runtime Cleanliness Checks

Before and after deploy, verify:

- runtime image/tag/digest;
- declared image/tag/digest;
- deployment repo or manifest git status;
- no unexpected local file edits;
- no new `.bak`, `.save`, `.codex` artifacts unless created intentionally;
- logs and health endpoint pass.

## PR/Merge/Build Gaps

If the user asks to deploy "the latest code" but PR/build status is unknown:

- inspect repo status and recent commits;
- inspect PR/check/build if available;
- identify image tag that corresponds to the commit;
- stop before production if the artifact cannot be tied to a commit.

## Hotfix Exception

Emergency hotfixes are allowed only through `$ths-hotfix-safety`:

- inspect;
- explain risk;
- backup;
- approval;
- mutate;
- verify;
- write backport note.

The final report must say whether the runtime is clean or has a pending backport/debt.

