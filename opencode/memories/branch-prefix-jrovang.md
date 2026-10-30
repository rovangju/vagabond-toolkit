---
name: branch-prefix-jrovang
description: Prefix new git branches with jrovang/ in all repos, Jira ticket key in the name when one exists
metadata:
  type: feedback
---

Name new git branches with the prefix `jrovang/`, in all repositories.

Format: `jrovang/<ticket>-<short-description>` where `<ticket>` is a Jira-style issue key (e.g. `FOO-123`) when one exists. When there is no ticket, use `jrovang/<short-description>`. Example: `jrovang/FOO-123-enable-foo-feature`.

**Why:** User's stated personal branch-naming preference.
**How to apply:** Whenever creating a git branch, use the prefix. If a repository mandates a different naming convention (CONTRIBUTING guidelines, CI checks, branch protection rules), follow the repository convention and mention that to the user.
