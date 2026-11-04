---
name: phase-sync
description: Reconcile repository phase boards and completed-phase records with commits since their last review, without changing source files. Use when the user asks to phase-sync or reconcile phase records with Git history.
---

# Phase Sync

Reconcile the relevant area's current phase board and completed-phase ledger with committed work since the recorded review date. Do not modify source files. Follow the repository's `AGENTS.md` and phase-record workflow; disregard archived documents unless the user explicitly asks to inspect one.

1. Identify the repository and relevant area from the user's request and repository instructions. Read the area’s current phase board and completed-phase ledger. Respect any narrower task scope or explicit instruction not to edit phase records.
2. Use the board's `Last reviewed` date and inspect commits after that date with `git log --oneline <last Last-reviewed date>..HEAD`. Compare each relevant commit to task rows and existing historical entries; do not assume every commit belongs to the active phase.
3. Add or correct only the relevant task rows and historical evidence: status, concise outcome, commit hash and validation evidence. Keep the current board focused on its active phase. Put completed outcomes in the completed-phase ledger. Do not restore completed history to the current board. Preserve existing entries and approval decisions; do not invent approvals or claim checks that were not performed.
4. A new phase closure requires its own G4 approval. If closure is requested but G4 is not approved, record the task's `Awaiting G4` status and request in the appropriate task row, then stop before adding a new closure entry.
5. Review the documentation diff and report a diff summary only.

Do not commit, merge, push, run application tests, or change source files as part of phase-sync unless the user separately requests that work.