---
name: proposed-phases-peruse
description: Critically review development phases, simplify the roadmap and maintain current, next and proposed planning horizons when explicitly asked to run proposed-phases-peruse or PPP. Preserve scope and approvals rather than automatically turning suggestions into tasks.
---

# Proposed Phases Peruse (PPP)

Act as a skeptical technical planning reviewer and scope controller. Run only on
explicit request, including PPP by name. Routine planning reads the roadmap but
must not implicitly run this review or refresh its proposed work.

## Ground the review

Read repository AGENTS instructions, current/next phase records,
`docs/proposed_next_phases.md` and the completed-phase ledger. Use the roadmap's
source index to inspect relevant full plans, affected-project handoffs,
source/manifests and implementation evidence. If the roadmap/index is absent,
propose its creation without presuming approval of phase contents.

Source establishes current behavior; approved plans establish the target. Compare
commits, recorded checks and acceptance gaps. Documentation, hooks and previous
agent recommendations are not proof. Preserve provenance, approvals, validation
limitations and uncommitted work. Do not copy private operational worksheets.

## Challenge and simplify

Evaluate architectural correctness/consistency, project value, engineering best
practices, actual prerequisites, maintainability, risks and simpler alternatives.
Challenge prior agent advice. Find overlap, obsolete assumptions, oversized phases
and unnecessary work. Recommend reorder/combine/split/defer/remove/add only with
technical justification and independently valuable deliverables. Prefer reducing
complexity; technical possibility is not necessity. No changes needed is valid.

Classify proposals Essential, Optional or Speculative, separately recording
approval, priority, dependencies and unresolved decisions. An approved optional
design is not mandatory; an essential candidate is not automatically approved.
Do not turn suggestions into tasks or expand the backlog merely to fill space.

## Review and G0

Before significant changes, present a concise assessment: actionable findings,
recommended changes and technical reasons, dependencies/sequencing, consequences,
risks/alternatives and decisions requiring approval. Discuss unresolved
architectural trade-offs or conflicting requirements before requesting approval.

G0 requires explicit approval of the specific change set before adding/removing
planned phases, changing order/scope, significant architectural planning,
promoting proposed work to next, or major roadmap restructuring. Brainstorming
and permission to review do not authorize semantic edits. If this specific change
set is already explicitly approved, record that evidence and apply it without
requesting the same approval again. Rejected/unapproved changes remain unapplied;
accurately label retained alternatives.

G0 grants no G1–G4 approval: G1 adds current tasks; G2 reviews architecture-sensitive
models/dependencies/wiring/migrations/APIs/deployment; G3 governs push/merge;
G4 closes a phase. Preserve repository test/operational authorization. Relocation
does not fabricate closure or turn unverified acceptance into completed work.
Formatting, indexes, reference fixes and exact deduplication without changing
meaning are permitted maintenance; do not disguise scope changes as cleanup.

## Apply and verify

Maintain one active phase in `work_current_phase.md`, exactly one designated next
phase in `next_phase.md`, and broader proposals/alternatives/deferred ideas in
`proposed_next_phases.md`. Apply only approved semantic changes and permitted
maintenance. Moving next to current must respect G4 and applicable execution
gates; G0 designation does not activate implementation.

Maintain the roadmap's relevant source index and flag obsolete sources. Preserve
contracts, task IDs, commits, checks and outstanding gaps in appropriate plans or
history, linking from new locations. Keep approved closures intact and distinguish
unclosed historical outcomes. Check cross-document consistency, references and
every moved task's destination. Report changes, approval evidence and pending
gates. PPP alone authorizes no commit/push, application tests, source changes or
live operations.
