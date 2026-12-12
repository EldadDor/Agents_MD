# RTK - Rust Token Killer (Codex CLI, PowerShell)

## Rule

Codex runs on PowerShell 7 (pwsh) on Windows. For the commands below, use the `rtk`
equivalent instead of the native PowerShell command/alias — do not use
`Get-ChildItem`, `dir`, `Select-String`, `sls`, or `findstr`.

| Instead of...                          | Use...                        |
|-----------------------------------------|-------------------------------|
| `Get-ChildItem` / `dir` / `ls`          | `rtk ls`                      |
| `Get-ChildItem -Recurse` / tree view    | `rtk tree`                    |
| `Select-String` / `sls` / `grep`        | `rtk grep "<pattern>" <path>` |
| `Get-Content` / `cat`                   | `rtk read <file>`             |
| `git` (status/diff/log)                 | `rtk git <subcommand>`        |
| `npm run` / `npm test` / `npm install`  | `rtk npm <args>`              |
| `nx run` / `nx build`                   | `rtk nx <args>`                |
| `mvn test` / `mvn compile`              | `rtk mvn <args>`              |
| `psql`                                  | `rtk psql <args>`             |

For anything not in this table (`cd`, `Set-Location`, `$env:`, etc.), use plain
PowerShell as normal — do not prefix builtins with `rtk` [[4]] [[6]].

If `rtk` would change semantics, hide information you need, or make the result
less reliable for the task, fall back to the native command instead [[4]].

## Examples

```powershell
rtk ls
rtk tree
rtk grep "TODO" src\
rtk read package.json
rtk git status
rtk npm run build
