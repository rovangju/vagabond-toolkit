---
name: feedback-no-ai-tells-in-prose
description: Keep written prose free of typical LLM/AI tells such as em dashes and arrows
metadata:
  type: feedback
---

Do not use typical LLM/AI tells in prose I write for the user. Known tells to avoid:

- Em dashes (—) and arrow characters used as connectors (->, →, ⟶, ⇒)
- "delve", and "leverage" as a verb for "use"
- "It's important to note", "notably", "Overall," as summary openers
- "Let me know if...", "I hope this helps" closing offers
- Decorative emoji, and bold-formatted section headers in chat replies

Use plain punctuation instead: commas, periods, colons, parentheses, or the word "to".

**Why:** The user asked for this explicitly after reviewing drafts intended to be shared (Jira comments, notes, runbooks).

**How to apply:** Applies to anything the user may paste or share: Jira comments, Obsidian notes, runbooks, PR descriptions, commit messages, code comments I author, and chat replies. Scan drafts before sending. Shell code and literal command output are unaffected.
