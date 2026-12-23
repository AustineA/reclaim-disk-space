---
name: reclaim-disk-space
description: Reclaim disk space on a macOS dev machine by clearing non-critical, regenerable data (Docker build cache, Gradle/uv/npm/pnpm caches, app updater caches, installer files, stale agent worktrees). Use when the user says the disk is full, asks to free/reclaim/clean up space, or a build fails with "No space left on device".
---

# Reclaim disk space (macOS dev machine)

Goal: free the most space with **zero data loss**. Survey first, delete caches freely, and **ask before** anything that might hold user state.

## 1. Survey (read-only)

```bash
zsh ~/.agents/skills/reclaim-disk-space/scripts/survey.sh
```

Note the starting free space (`/System/Volumes/Data` is the volume that matters, not `/`). Report the top consumers before deleting anything.

The survey looks for projects in `~/Code`, `~/Codes`, `~/Developer`, `~/Projects` and `~/dev`. If they live elsewhere, pass the folders as arguments.

## 2. Tier 1: pure caches (the user asking to reclaim space is enough approval)

These rebuild themselves. The only cost is a slower first build afterwards. Run them, then re-check `df`.

```bash
setopt null_glob   # zsh: an unmatched glob would otherwise abort the whole rm line
# Stop Gradle daemons first so cache files aren't locked
pkill -f GradleDaemon 2>/dev/null
docker builder prune -af                         # Docker build cache, often the single biggest win
rm -rf ~/.gradle/caches ~/.gradle-*/caches       # Gradle (incl. EAS-local gradle homes)
uv cache clean 2>/dev/null || rm -rf ~/.cache/uv
pnpm store prune
npm cache clean --force
xcrun simctl delete unavailable
rm -rf ~/Library/Caches/JetBrains ~/Library/Caches/deno \
       ~/Library/Caches/com.todesktop.*.ShipIt     # Cursor updater cache
rm -rf ~/Library/Developer/Xcode/DerivedData/*
```

Known gotchas:
- `~/Library/Caches/dotslash` holds a signed `.app` bundle that macOS protects, so `rm` fails with "Permission denied" even after `chmod`. Skip it (about 0.5 GB). Don't fight it.
- Always pipe noisy deletes through `tail`, or the output floods context.

## 3. Tier 2: ask first (might hold user state or be in active use)

Present these as a numbered list with sizes and a recommendation, then wait for the user's pick.

| Item | Command | Check before deleting |
|---|---|---|
| Agent worktrees (`<project>/.claude/worktrees`) | `git worktree remove --force --force <path>` then `git worktree prune` | See "Worktree safety" below |
| Docker unused images | `docker image prune -af` | Images used by **stopped containers** are kept, so the real gain is often far below "reclaimable" |
| Docker stopped containers | `docker container prune -f` | They can hold state; list them with `docker ps -a` first |
| Downloads installers | see below | Only `.dmg`/`.xip`/`.pkg`; leave zips, apks, docs |
| Old worktree `node_modules` | `rm -rf <wt>/node_modules` | Regenerable with `pnpm install` |
| Android system images / AVDs | `sdkmanager --uninstall` / delete `.avd` | Ask which emulators are still used |
| iOS sim runtimes | `xcrun simctl runtime delete <id>` | Keep the one the project targets |
| Xcode Archives | `~/Library/Developer/Xcode/Archives` | Old release builds; the user may want dSYMs |

Downloads delete. zsh aborts on an unmatched glob ("no matches found"), so use `null_glob`:

```bash
setopt null_glob; cd ~/Downloads; f=(*.dmg *.xip *.pkg); printf '%s\n' "${f[@]}"; rm -f -- "${f[@]}"
```

### Worktree safety

For each worktree, confirm all of the following before removing it:
1. `git -C <wt> status --porcelain` has no real changes. A lone ` M apps/<submodule>` line is only a **submodule pointer**; check inside the submodule instead.
2. Each submodule is clean (`git -C <wt>/<sub> status --porcelain`), and its HEAD is on a remote branch (`git branch -a --contains <sha> | grep remotes/`).
3. A detached-HEAD worktree's commit is contained in some branch (`git branch -a --contains <sha>`).

Removing a worktree keeps its branch, so committed work survives.

The auto-mode classifier may **block** worktree removal ("Interfere With Workloads"), because other agent sessions may be using them. Don't work around it. Give the user the command to run with `!` themselves, or tell them to add a permission rule.

## 4. Report

- Free space before and after.
- A table of what was cleared and how big it was.
- What was skipped or blocked, and why.
- The remaining Tier 2 options with sizes.
