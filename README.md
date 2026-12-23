# Reclaim Disk Space

Agent skill: free disk space on a macOS dev machine by clearing regenerable caches, and asking before anything that might hold your work

## Included skills

- `reclaim-disk-space`

## Installation

```bash
npx github:AustineA/reclaim-disk-space
```

This installs the skills separately at:

```text
~/.agents/skills/reclaim-disk-space/
```

It then symlinks them into detected Claude Code, Codex, Cursor, Windsurf, Antigravity, Trae, and Amp installations.

Other commands:

```bash
npx github:AustineA/reclaim-disk-space update     # install the latest version if GitHub has a newer commit
npx github:AustineA/reclaim-disk-space status     # installed commit, where it's installed and linked
npx github:AustineA/reclaim-disk-space uninstall  # remove the copies and their links
```

## Updating

```bash
npx github:AustineA/reclaim-disk-space update
```

It compares the latest commit on GitHub with the one recorded at install time. If yours is older, it clones the latest version and installs it. The installed copy is replaced, not merged, so files removed from a skill don't linger. Restart your agent afterwards.

## Usage

After installation, ask your agent to reclaim disk space.

## Package structure

```text
bin/
  install.mjs
skill/
  reclaim-disk-space/
    SKILL.md
    scripts/survey.sh
package.json
```

## License

MIT
