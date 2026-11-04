# Password Manager Central

Read and follow `.codex/AGENTS.md` for repository-wide instructions.
Also read `C:/Users/eadno1/.codex/RTK.md` for PowerShell command conventions.

For upcoming vault work, `docs/vault-security-and-rotation-plan.md` is the
approved source of truth: client encryption with a trusted Python/GCP key service.
The archived diagram at `docs/archive/ARCHITECTURE.md` is obsolete; do not use it as current design guidance.
Source code establishes current behavior; the approved plan establishes the target.
Read the affected project's `AGENTS.md` and `docs/HANDOFF.md`. Work one project
at a time; record shared contracts before dependent changes. Keep the shared
phase board and G0–G4 approvals, read-only `.codex/hooks.json` preflight and
`.codex/tester.toml` workflow. Hooks do not grant gate approval or prove tests ran.
Delegate substantial authorized testing to the tester and review its results.

Planning: `docs/work_current_phase.md` contains one current phase;
`docs/next_phase.md` contains exactly one next phase. Read
`docs/proposed_next_phases.md` before planning forward; only explicitly invoked
PPP (`$proposed-phases-peruse`) critically reviews/refreshes the broader roadmap.
See [PPP](C:/Users/eadno1/.codex/skills/proposed-phases-peruse/SKILL.md).
G0 requires specific approval for significant phase/roadmap/scope/order or
architectural planning changes and promotion from proposed to next; it grants no
G1–G4 approval. Nonsemantic formatting/index/reference/exact-duplication fixes are
permitted maintenance. Detailed gates remain in `.codex/AGENTS.md`.
