#!/usr/bin/env zsh
# Read-only disk survey for a macOS dev machine. Deletes nothing.
setopt null_glob

# Project folders: pass them as arguments, or the common ones are used.
typeset -a roots projects
for r in "$@"; do [ -d "$r" ] && roots+=("${r%/}"); done
(( $# )) || for r in ~/Code ~/Codes ~/Developer ~/Projects ~/dev; do [ -d "$r" ] && roots+=("$r"); done
for r in $roots; do projects+=("$r"/*(/)); done

echo "== FREE SPACE"
df -h /System/Volumes/Data | tail -1

echo "\n== KNOWN CACHES / DEV DATA"
for d in \
  ~/Library/Developer/Xcode/DerivedData ~/Library/Developer/Xcode/Archives \
  ~/Library/Developer/Xcode/iOS\ DeviceSupport ~/Library/Developer/CoreSimulator/Devices \
  ~/Library/Developer/CoreSimulator/Caches ~/Library/Caches ~/.gradle/caches ~/.gradle-* \
  ~/.android/avd ~/Library/Android/sdk/system-images ~/.npm ~/Library/pnpm/store ~/.pnpm-store \
  ~/.cache ~/.cocoapods ~/Library/Caches/CocoaPods ~/Downloads ~/Library/Containers/com.docker.docker; do
  [ -e "$d" ] && du -sh "$d" 2>/dev/null
done

echo "\n== TOP OF ~/.cache AND ~/Library/Caches"
du -sh ~/.cache/* ~/Library/Caches/* 2>/dev/null | sort -hr | head -15

echo "\n== ~/Library/Application Support (top 10)"
du -sh ~/Library/Application\ Support/* 2>/dev/null | sort -hr | head -10

echo "\n== PROJECTS (top 15) in ${roots:-no project folder found}"
(( $#projects )) && du -sh $projects 2>/dev/null | sort -hr | head -15

echo "\n== AGENT WORKTREES (.claude/worktrees)"
for p in $projects; do
  [ -d "$p/.claude/worktrees" ] && du -sh "$p/.claude/worktrees" 2>/dev/null
done | sort -hr

echo "\n== REGENERABLE PROJECT DIRS (node_modules / ios / android)"
for p in $projects; do
  for s in node_modules ios android; do [ -d "$p/$s" ] && du -sh "$p/$s" 2>/dev/null; done
done | sort -hr | head -25

echo "\n== DOWNLOADS INSTALLERS"
installers=(~/Downloads/*.dmg ~/Downloads/*.xip ~/Downloads/*.pkg)
(( $#installers )) && ls -lh $installers 2>/dev/null | awk '{print $5, $NF}'

echo "\n== SIM RUNTIMES"
xcrun simctl runtime list 2>/dev/null | grep -E 'iOS|Total'

echo "\n== DOCKER"
docker system df 2>&1 | head -6
