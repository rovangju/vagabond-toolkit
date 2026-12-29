---
name: consensus
description: Get a multi-model consensus by delegating to other models via parallel `opencode run` invocations. Use only when the user explicitly asks for consensus, a multi-model panel, or weighing/validating an option with other models. Do not invoke for ordinary decisions, routine second opinions, or when the user has not explicitly requested a panel.
---

# Consensus

Delegate a decision, strategy, or approach to a panel of *other* models, run
independently, then synthesize. This skill is **advisory only**: it weighs
options and surfaces dissent. It never makes the decision for the user and
never acts on one.

## Ground rules

- **Explicit only.** Do not load or use this skill unless the user explicitly
  asked for consensus / a multi-model panel.
- **Orchestrator does not vote.** The current model frames the brief, runs
  the panel, anonymizes, and synthesizes. Its own opinion appears only as a
  clearly-labeled orchestrator note, never as a panelist vote.
- **Brief + attachments only.** Panelists answer from the shared brief and
  attached files. No repo browsing, no commands, no edits. Use
  `--agent plan` (read-only) and never `--auto`.
- **Independence first.** Round 1 is blind and parallel. Never summarize
  round 1 into a leading narrative before round 2 — present anonymized
  answers only.
- **Preserve dissent.** Never force a consensus that is not there. Report
  minority views and unresolved disagreements in substance.
- **No side effects.** No files written to the project, no memory writes,
  no implementation. Output is a chat synthesis. Temp briefs go in a
  `mktemp -d` directory under the system temp dir and are removed after
  synthesis unless the user asks to keep them.

## 1. Classify stakes and size the panel

| Tier | Size | When |
|---|---|---|
| Quick | 2 | Reversible, low blast radius, validating one preferred option, time/cost-sensitive |
| Normal | 3 | Default for most decisions and strategies |
| High | 5 | Irreversible, prod data, security, migrations, spend, multi-team impact, precedent-setting |

State the tier and why in one line before spawning anything. If the user
specified a size or models, use theirs instead.

## 2. Pick the panel

Distinct families, one model per family, **excluding the current/orchestrating
model**. Verify IDs with `opencode models` if unsure — never invent a model
ID or variant.

| Tier | Panel |
|---|---|
| Quick (2) | `github-copilot/claude-sonnet-5.6#medium` + `vllm-muse/Muse-Glimmer-1.5-30B#high` |
| Normal (3) | `github-copilot/claude-sonnet-5.6#high` + `github-copilot/gpt-6.2-sol#high` + `vllm-muse/Muse-Glimmer-1.5-30B#high` |
| High (5) | `github-copilot/claude-opus-5.6#high` + `github-copilot/gpt-6.3-astra#high` + `github-copilot/gemini-helium#high` + `github-copilot/kimi-k3.1-pro#high` + `vllm-muse/Muse-Glimmer-1.5-30B#xhigh` |

Effort is tiered, not maximal: quick uses `medium` (frontier) / `high`
(local is cheap); normal uses `high`; high uses `high` (Copilot) / `xhigh`
(local). Do not use `max` or `xhigh-no-preserve` by default.

Substitution, in order, when a slot is the current model or unavailable:
Claude: Opus → Sonnet → Fable 5.2 → Haiku 5.5. GPT: `gpt-6.3-astra` →
`gpt-6.2-sol` → `gpt-6.1-terra` → `gpt-6-luna`. Gemini: `gemini-helium` →
next Gemini from `opencode models`. Fourth family: `kimi-k3.1-pro` →
`grok-4.7`. Local: `vllm-muse/Muse-Glimmer-1.5-30B` (default: it always
thinks, and its `none` variant maps to `low`) → `vllm-qwen4/Qwen4-35B` (only
when its endpoint is running; has no `medium` variant — map to `low` or
`high`) → `vllm/ukisai/Swift-1.5-Qwen3.8-Flash-Next-W4A16-AutoRound`.

## 3. Failure, quorum, timeout

- Timeout: 10 minutes per `opencode run`. One retry at a lower effort
  variant on timeout/failure, then drop that panelist.
- Quorum: quick needs 2/2; normal 2/3; high 3/5.
- Below quorum: report a degraded result — a single remaining answer is
  "single-model validation", never "consensus". State which models failed.
- Round 2 runs only for panelists who completed round 1. A panelist who
  drops in round 2 keeps their round-1 position, flagged as unrevised.

## 4. Frame and write the brief

Extract: the decision, options (generate 2–4 if none given), constraints,
non-goals, success criteria, and mode — **weigh all options** or **validate
a preferred option**. Ask the user only if the decision itself is missing;
otherwise proceed and state assumptions.

Write one self-contained brief, identical for every panelist:

```markdown
# Consensus brief

## Decision
<one sentence: what must be decided>

## Mode
<weigh all options | validate preferred option: <option>>

## Context
<background, current state, why this matters>

## Options
- **A — <name>**: <description>
- **B — <name>**: <description>
...

## Constraints
<hard limits: cost, time, compatibility, security, reversibility>

## Non-goals
<explicitly out of scope>

## Success criteria
<how a good outcome is judged>

## Evidence
<facts from attached files, with file names; flag anything unverified>

## Unknowns
<what is not known — panelists must not invent answers to these>
```

Attach user evidence with `--file` on every invocation, identically.

## 5. Round 1 — blind, parallel

Launch one background shell per panelist, all at once, redirecting each
to its own JSON file in the temp dir:

```sh
opencode run --standalone --agent plan --format json --archived \
  --title "consensus-r1-<slug>" \
  -m <provider/model#variant> \
  --file <brief.md> [--file <evidence> ...] \
  "<round-1 prompt>" > <temp>/r1-<slot>.json 2> <temp>/r1-<slot>.log
```

Round-1 prompt (fill `<...>` from the brief):

> Answer from the attached brief and files only. Do not use tools, browse
> files, or run commands. You are one of several independent panelists;
> you cannot see the others' answers. If the brief is missing something,
> say so under Missing information — do not invent it.
>
> Use exactly these headings:
> - **Verdict**: your recommended option (or "no clear winner")
> - **Ranking**: all options, best first, with one line of justification each
> - **Strongest argument**: for your top option
> - **Main risks**: for your top option
> - **What would change your mind**
> - **Confidence**: low / medium / high, and why
> - **Missing information**: gaps that could change the answer

Wait for all background runs to finish, then extract each final answer
from its JSON. A failed run goes through the retry/quorum rules above.

## 6. Round 2 — anonymized cross-review

Strip all model/provider names and identities. Relabel answers Panelist A,
B, C… (preserve the original set order; do not rank or summarize them).
Give each round-1 panelist the *same* anonymized bundle of round-1
answers, via a new temp file, with this prompt:

> You are one of several panelists. Below are anonymized round-1 answers
> from the whole panel, including possibly your own — you cannot tell
> which is yours. Answer from the attached brief, files, and these
> answers only. Do not use tools, browse files, or run commands.
>
> 1. Attack the weakest point of the currently leading option. Do not
>    defer to the majority or restate your own position.
> 2. Flag any factual or logical error you see in any answer.
> 3. Revise your ranking only if the other answers genuinely change it.
>
> Use exactly these headings:
> - **Weakest point of the leading option**
> - **Errors or gaps in the panel**
> - **Final ranking**: all options, best first
> - **Changed my mind?**: yes/no, and what changed it
> - **Final confidence**: low / medium / high, and why

Same invocation shape as round 1, with `--title "consensus-r2-<slug>"` and
the anonymized bundle attached instead of (plus) the brief. Round 2 is
the panelist's final position.

## 7. Synthesize — advisory, dissent preserved

Present in chat, using the panelists' round-2 positions (round 1 shown
where a position changed):

```markdown
## Consensus: <decision>

**Panel**: <n> of <m> responded (<tier>). <list models that responded;
note any failures/dropouts and quorum status>.
**Consensus level**: unanimous / majority / split / no consensus

| Panelist | Round 1 | Round 2 |
|---|---|---|
| <model> | <verdict> | <final verdict> |

### Recommendation
<one option, with the reasoning that survived cross-review>

### Dissent and unresolved points
<minority positions in substance, attacks that were not answered,
questions the panel could not settle — do not smooth these over>

### Risks to watch
<main risks for the recommended option>

### Decision needed from you
<the exact choice / approval requested; no action taken>
```

If there is no consensus, say so plainly and present the contending
options rather than picking a winner. Never implement, edit, or commit
anything based on the result.
