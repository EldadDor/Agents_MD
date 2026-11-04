---
name: sweep-docs
description: Review project documentation for stale, redundant, or superseded files and prepare a conservative archive proposal that preserves their directory structure.
metadata:
  short-description: Review and archive stale project docs
---

# Sweep Docs

Review a repository's `docs/` tree for documents that may no longer be needed and prepare an evidence-based archive proposal. Do not treat age or lack of links alone as proof that a document is obsolete.

## Repository rules first

Read the repository's applicable `AGENTS.md` instructions and follow its documentation, phase-record, and approval rules. In this repository, `docs/archive/` is explicitly excluded from ordinary discovery and reading; do not list, search, index, summarize, or inspect archived content. Keep archive proposals subject to the repository owner's review. A request to create or run this skill does not itself approve moving particular files.

## Keep review context small

Use a staged review so the first pass does not load every document body:

1. Inventory paths under `docs/`, excluding `docs/archive/`, generated files, and irrelevant binary assets. Capture file size and modification time only as weak signals.
2. Build a compact index from each document's title, headings, front matter or opening summary, and links/references. Avoid copying full text into the index.
3. Compare the index with authoritative/current docs, phase boards, task overview, and repository references. Search for references to candidate paths without searching inside `docs/archive/`. Check Git history when available for last change and related replacement documents; history is supporting evidence, not proof of current usefulness.
4. Record findings in a scratch manifest outside the repository (for example, a file under the system temp directory). For each path retain a content hash, title, short purpose, reference/dependency findings, likely status, confidence, and the specific question still needing review. Reuse the manifest in later batches only when the file hash still matches; re-index changed files. Never put full document bodies in the manifest.
5. Read a candidate's relevant sections only when the metadata and reference checks cannot resolve its role. Review candidates in small batches and keep a concise decision table, rather than re-reading already indexed files. Re-open only changed candidates or evidence needed to resolve a decision.

A useful candidate table includes: path, apparent purpose, evidence it is superseded or unused, inbound references, confidence, and recommendation (`keep`, `review`, or `propose archive`). Preserve uncertainty explicitly. Current contracts, active plans, approval/evidence records, and uniquely valuable historical decisions should normally be retained unless there is clear evidence they have been superseded and no longer need to be discoverable.

## Propose and move

First present the candidate list with concise reasons and ask the user to choose the files to archive. Do not move files before that choice. For approved paths:

- Move each file to `docs/archive/<same relative path>`; create parent directories as needed.
- Check for destination collisions and stop on any collision rather than overwriting.
- Review live inbound links and navigation affected by the move. Update only links made stale by the approved moves, preserving the repository's documentation conventions; do not rewrite document content for unrelated cleanup.
- Verify the source is gone, the destination exists with the same content, the directory structure is preserved, and live references resolve where practical. Continue to exclude archived content from ordinary discovery and future sweeps.

Report what was inventoried, which files were proposed and why, what the user approved and what moved, link updates, and checks performed. If no file clearly qualifies, report that outcome instead of forcing an archive candidate.
