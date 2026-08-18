---
description: Add standard repository configuration files without overwriting existing settings.
---

Scaffold the current Git repository with the user's standard baseline files.

First, confirm the current directory is inside a Git work tree with `git rev-parse --show-toplevel`. If it is not, stop and tell the user that `/scaffold` must be run from a Git repository. Make all changes at the reported work-tree root, not necessarily the current directory.

Read the templates from `~/.config/opencode/commands/scaffold/editorconfig`
and `~/.config/opencode/commands/scaffold/gitignore` before making changes.

Create `.editorconfig` only if it does not already exist, using the
`editorconfig` template exactly.

Ensure `.gitignore` contains the sections and rules in the `gitignore`
template. Create it if absent. If it exists, preserve its content and append
only rules that are not already covered by an equivalent existing rule. Do not
duplicate entries or reorder existing rules.

Do not modify any other files, install tooling, initialize Git, or make a commit. Report which files were created or updated, and note any existing configuration that was intentionally left unchanged.
