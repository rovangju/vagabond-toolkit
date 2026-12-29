#!/usr/bin/env bash
# Post-sync adapter for the impeccable skill (github.com/pbakaus/impeccable).
#
# The repo's `plugin/skills/impeccable` build is harness-neutral: it refers to
# its launcher via "${CLAUDE_SKILL_DIR}" (SKILL.md) and "<skill-base-dir>"
# (reference files), and it targets Claude Code's AskUserQuestion tool.
# `npx impeccable install` ships an OpenCode-specific build with those resolved.
# This transform reproduces that adaptation on top of the upstream source so
# sources.json can track upstream instead of a hand-hydrated copy.
#
# It is idempotent; safe to run repeatedly via scripts/sync-sources.sh.
set -euo pipefail

DEST="${1:?usage: $0 <destination-dir>}"
[[ -d "$DEST" ]] || { printf 'Destination does not exist: %s\n' "$DEST" >&2; exit 1; }

# 1. Resolve launcher references the way `npx impeccable install` does.
#    SKILL.md: quoted "${CLAUDE_SKILL_DIR}/scripts/impeccable[.cmd]" paths become
#    concrete .opencode paths (quotes dropped); remaining prose mentions of the
#    Claude-specific ${CLAUDE_SKILL_DIR} token become the harness-neutral
#    <skill-base-dir> term the OpenCode installer uses. Reference files get the
#    bare <skill-base-dir> token resolved to the concrete install path.
perl -pi -e '
  s/"\$\{CLAUDE_SKILL_DIR\}\/scripts\/impeccable(\.cmd)?"/.opencode\/skills\/impeccable\/scripts\/impeccable$1/g;
  s/call `& /call /g;
  s/\$\{CLAUDE_SKILL_DIR\}/<skill-base-dir>/g;
' "$DEST/SKILL.md"
find "$DEST/reference" -name '*.md' -print0 | xargs -0 perl -pi -e '
  s{<skill-base-dir>}{.opencode/skills/impeccable}g;
'

# 2. Swap Claude Code AskUserQuestion for OpenCode's question tool.
find "$DEST" -name '*.md' -print0 | xargs -0 perl -pi -e '
  s/Ask with the AskUserQuestion tool/Ask with the `question` tool/g;
'

# 3. SKILL.md frontmatter: OpenCode description + allowed-tools.
python3 - "$DEST/SKILL.md" <<'PY'
import pathlib, re, sys

path = pathlib.Path(sys.argv[1])
text = path.read_text(encoding="utf-8")

description = (
    'description: "Use when the user wants to design, redesign, shape, critique, '
    'audit, polish, simplify, harden, animate, or otherwise improve a frontend '
    'interface: websites, landing pages, dashboards, product UI, components, forms, '
    'settings, onboarding, empty states, and native iOS or Android screens. Handles '
    'UX review, hierarchy, layout, typography, color, motion, UX copy, accessibility, '
    'responsive behavior, edge cases, and capturing or documenting design systems '
    '(DESIGN.md, tokens). Also for making bland UI bolder, loud UI quieter, or '
    'ambitious visual effects. Not for backend-only or non-UI tasks."'
)
# Replace the single-line description value in the frontmatter block.
text = re.sub(
    r'^description: .*$',
    lambda m: description if m.group(0).startswith('description: "') else m.group(0),
    text, count=1, flags=re.MULTILINE,
)

allowed_tools = (
    "allowed-tools:\n"
    "  - Bash(npx impeccable *)\n"
    "  - Bash(.opencode/skills/impeccable/scripts/impeccable *)\n"
)
if "allowed-tools:" not in text:
    text = re.sub(
        r'^(license: .*\n)',
        r'\1' + allowed_tools,
        text, count=1, flags=re.MULTILINE,
    )

path.write_text(text, encoding="utf-8")
PY

printf 'Transformed %s for OpenCode\n' "$DEST"
