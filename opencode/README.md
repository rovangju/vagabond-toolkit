# OpenCode scaffold

This directory is intended to be symlinked into `~/.config/opencode` by folder.

## Local resources

- `AGENTS.md`
- `agents/`
- `commands/`
- `memories/`
- `prompts/`
- `skills/`
- `tui.json`

Run `./scripts/setup.sh` to link these resources into
`~/.config/opencode`. It replaces only empty existing directories and otherwise
fails without modifying an existing path.

### Memory

`AGENTS.md` defines the memory workflow. The `memories/` folder stores markdown
memory files: one behavior per file, with frontmatter (`name`, `description`,
`metadata.type`), then the rule, a **Why:** line, and a **How to apply:** line.

## Curated third-party resources

`sources.json` declares the exact third-party paths to mirror:

```json
{
  "sources": [
    {
      "name": "mattpocock-skills",
      "repository": "https://github.com/mattpocock/skills.git",
      "ref": "main",
      "source": "skills/productivity/grilling",
      "destination": "skills/grilling"
    }
  ]
}
```

Run `scripts/sync-sources.sh` to clone or refresh each source in the ignored
`.cache/sources/` directory and mirror its selected path into this scaffold.
Run `scripts/sync-sources.sh --dry-run` to review the planned fetches and syncs.
