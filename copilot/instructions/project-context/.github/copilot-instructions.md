# Project context policy

## Mandatory context boundary

- Before reading, searching, editing, creating, deleting, or reasoning about any project file or directory, read `.projectContext` in the repository root.
- `.projectContext` is an **allowlist**, not an ignore file. It uses `.gitignore`-style patterns, but every listed pattern means: **this file type or folder IS included in the allowed project context**.
- Use **only** files and directories matched by the patterns in `.projectContext` as project context.
- Do not use, read, search, summarize, modify, create, or rely on any file or directory that is not explicitly matched by `.projectContext`.
- If a requested task requires context outside the allowlist, stop and tell the user which additional path, file type, or directory must be added to `.projectContext`. Do not silently broaden the context.

## Pattern interpretation

- Treat `.projectContext` patterns as `.gitignore`-style glob patterns.
- A pattern ending with `/` includes an entire directory and its contents.
- A pattern such as `*.py` includes matching files anywhere in the project unless a more specific rule says otherwise.
- A pattern such as `src/**` includes everything beneath `src/`.
- A pattern such as `docs/*.md` includes Markdown files directly inside `docs/`.
- If patterns conflict, prefer the most specific matching pattern.
- If `.projectContext` is missing, empty, or cannot be parsed, do not assume access to the repository. Ask the user to provide or repair it before proceeding.

## Symbolic links

- Treat symbolic links as ordinary project folders or files when their target path is included by `.projectContext`.
- Resolve a symlink only far enough to determine whether its target is covered by an allowlist pattern.
- If a symlink points outside the repository, include it only when its path or target is explicitly covered by `.projectContext`.
- Never traverse a symlink to discover or use additional context that is not allowed by `.projectContext`.

## Tooling and commands

- When running build, test, lint, formatting, or analysis commands, restrict file arguments, working directories, and generated outputs to allowed paths whenever possible.
- Do not inspect environment variables, secrets, credentials, caches, global configuration, or unrelated system files to compensate for missing project context.
- Do not infer project structure, dependencies, conventions, or APIs from files outside the allowlist.
- If required context is unavailable, state the limitation and request an update to `.projectContext`.

## Response behavior

- Clearly identify when a task cannot be completed because needed context is excluded.
- Do not fabricate file contents, APIs, configuration, dependencies, or project behavior.
- Prefer asking for an allowlist update over accessing excluded material.
- Keep all edits confined to allowed paths unless the user explicitly approves an exception.