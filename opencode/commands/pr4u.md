---
description: Format the last PR created in this session as a "pr4u!" message, optionally copy to clipboard
---

Build a "pr4u" message for the most recent pull request created in this session.

1. Find the last PR created in this session (e.g. the URL printed by the last `gh pr create`). If none was created in this session, say so and stop; do not guess or pick one from the repo. If arguments were provided, treat them as the PR URL or number to use instead: $ARGUMENTS
2. Get its exact title with `gh pr view <url> --json title --jq .title` rather than relying on memory, since the title may have been edited.
3. Output exactly this text, on one line, with no extra commentary:

   `pr4u! <PR URL> (<PR title>)`

   Example: `pr4u! https://github.com/my-org/my-repo/pull/123 (chore(dev): POOFY-123 migrate DynaKube manifest to v1beta4)`

4. Use the question tool to ask whether they want it copied to the clipboard, with options Yes and No.
5. If they answer Yes, copy the exact text from step 3 with `printf '%s' '<text>' | pbcopy` (no trailing newline), then confirm it was copied. If No, do nothing further.
