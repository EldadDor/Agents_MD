# Password Manager Central

## Scope

This monorepo contains a FastAPI backend (`password-manager-backend/`), Express
backend (`password-manager-backend-ts/backend/`), React/Vite frontend
(`password-manager-backend-ts/frontend/`), Android app (`password-manager-android/`),
and deployment configuration (`k8s/`, `.github/workflows/`, Docker/Compose files).
Identify affected components first and keep changes within them unless the
requested behavior crosses a boundary. Do not launch or message other agents
unless the user authorizes it.

Before implementation, read `docs/work_current_phase.md`, `docs/next_phase.md`,
`docs/proposed_next_phases.md` before planning forward, `PROJECT_STRUCTURE.md`,
and the relevant code or manifests. Documentation is
context: resolve conflicts against source and report them. Use targeted references:
`k8s/README.md`, the TS backend architecture diagram,
Android `Guides.md`, and `.github/copilot-instructions.md`. Treat the Android
implementation plan as historical. Ignore `1/k8s/`, tarballs, and `docs/archive/`
unless the user explicitly requests them.

Read only files relevant to the requested component; do not sweep documentation
or source trees for routine work. Nested `AGENTS.md` files refine these rules.
Explicit user requests take precedence.

## Phase records and gates

`docs/work_current_phase.md` contains only one active phase;
`docs/next_phase.md` contains exactly one next phase. The broader roadmap and
source index live in `docs/proposed_next_phases.md`: read before planning forward;
only explicitly invoked PPP (`$proposed-phases-peruse`) reviews/refreshes it.
`docs/complete_phases.md` preserves approved closures and clearly labeled unclosed
historical outcomes. Moving tasks does not close a phase.
Before work, add the requested task or move an approved backlog item to the board
with scope, affected areas, validation plan, and Last reviewed date. Documentation
maintenance requested by the user is authorized; other Markdown edits require an
explicit documentation request.

| Gate | Trigger | Record and present |
| --- | --- | --- |
| G0 | Add/remove phases, change order/scope, significant architectural planning, promote proposed to next, or major restructuring | Assessment, technical justification, consequences/alternatives and explicit approval of the specific change set |
| G1 | Add a task to the current phase | Scope, areas, validation plan |
| G2 | New module, dependency, wiring, migration, public API, or deployment architecture | Approach, alternative, rollback/migration |
| G3 | Push or merge | Files, checks, commit, limitations |
| G4 | Close a phase | Outcomes and carry-over |

G0 complements G1–G4 and grants no execution/delivery approval. Resolve
architectural trade-offs/conflicting requirements before requesting G0. Apply only
approved semantic changes; formatting, indexes, reference repair and exact
deduplication without meaning changes are permitted maintenance.

At a gate, record `Awaiting G<n>` and wait for approval unless the user explicitly
authorized that action. Complete each task row with files, checks, commit when one
exists, and checks not run; update Last reviewed. Do not commit against a Not
started task or close a phase without G4. End change reports with the phase-record
status.

## Development rules

- Reuse existing patterns and preserve API, encrypted-data, and key-format compatibility.
- Python is FastAPI/Pydantic on Python >=3.12; use uv and `pyproject.toml`.
  Firestore is the only application datastore; keep Firebase, Firestore, and GCP
  Secret Manager integrations separate.
- TypeScript uses pnpm in `password-manager-backend-ts/`; the backend is Express
  with Zod patterns and strict typing. Do not add npm/yarn lockfiles.
- Web is React/Vite: reuse existing routes, components, and API conventions.
- Android uses the Gradle wrapper, version catalog, Compose, Hilt/KSP, Room,
  Retrofit, and its existing package layout.
- Do not add or configure a database. Keep containers, ports, environment names, and
  TS Docker build contexts consistent; TS images build from the TS workspace root.
- Do not introduce frameworks, state libraries, UI libraries, HTTP clients, or Android
  build approaches unless the request requires them and G2 is satisfied.
- Use the smallest relevant non-test check when it is safe and authorized; state both
  what ran and what did not. Do not run checks against live services without approval.
- Do not write or run tests unless explicitly requested. Do not install dependencies
  or start services merely for validation. Prefix authorized commits with the task ID.

## Local Kubernetes and ArgoCD

`k8s/` is active. Its root Application watches `k8s/argocd/apps/` from remote Git
HEAD; automated sync with prune/selfHeal means pushed watched-path changes can affect
workloads. Local edits alone do not sync ArgoCD.

Local Applications deploy Python, TS backend, and frontend to `password-manager`;
ArgoCD uses `argocd`. Local values set image pull policy to `Never` and build-images-local
builds and loads three latest-tagged images into kind (default `argocd-lab`). k3d commands
are commented alternatives. Traefik hosts: `pm.local`, `api.pm.local`, and `api-py.pm.local`.
Frontend `/api/` proxies to the TS backend, which calls `pm-python-backend-svc:8000`.
Firestore is the datastore. Check that ArgoCD can read each referenced local values file;
the Applications do not configure `ignoreMissingValueFiles`.

The charts reference `pm-python-backend-secret`, `pm-gcp-secret`, and
`pm-ts-backend-secret`. Local secret creation is a deliberate cluster operation;
inspect references without reading their values. Do not update deployment manifests
as a byproduct of application work.

The VPS frontend Application points to the same in-cluster destination and has a
placeholder image tag; inspect it before enabling it. Keep GitHub Actions VPS Compose
deployment distinct from local ArgoCD. Inspect secret names and keys only; never expose
values. External Secrets Operator is a future proposal, not an installed dependency.

## Safety and preflight

Do not start, stop, configure, deploy, sync, apply, prune, rotate, or modify Docker,
Kubernetes, ArgoCD, cloud services, or secrets unless explicitly asked. Confirm target
context and namespace before an authorized cluster mutation. Do not edit credentials,
`.env`, service-account JSON, or signing material without a request. Never print secrets,
vault plaintext, or encryption keys. Preserve unrelated staged/untracked work and do not
stage it as part of a scoped change.

Before an authorized change that crosses services, identify the request path and its
contracts. For example, the web app calls the TS backend, which proxies relevant API
requests to the Python backend; keep all three configurations compatible.

Hooks must remain read-only diagnostics. `.codex/hooks.json` runs the PowerShell Git
preflight; `.codex/config.toml` scopes safe.directory to this checkout. Update that path
for another worktree and never use `*`. The hook discovers its repository from event cwd
and returns JSON warnings; client support and trust state determine whether it runs.

## Testing delegation

Delegate substantial testing work to the `tester` subagent.

The main agent is responsible for:
- Architecture and implementation
- Reviewing testing results
- Correcting production code

The tester is responsible for:
- Running relevant tests
- Investigating failures
- Reporting results

Wait for the tester before declaring work complete.

Explicit user instructions override this file; nested `AGENTS.md` refines its scope.
