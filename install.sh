#!/bin/bash
# Connect every AI coding agent on this computer (macOS or Linux) to the shared AGENTS.md.
# Safe to run again. Existing rule files are backed up, never deleted.
set -euo pipefail

repo="$HOME/global-config"
rules="$repo/AGENTS.md"
stamp=$(date +%Y%m%d-%H%M%S)

if [ -d "$repo/.git" ]; then
  git -C "$repo" pull --ff-only --quiet
else
  git clone --quiet https://github.com/jinxianbiao5200-art/global-config.git "$repo"
fi

link() {
  mkdir -p "$(dirname "$1")"
  [ "$(readlink "$1" || true)" = "$rules" ] && return
  if [ -e "$1" ] || [ -L "$1" ]; then mv "$1" "$1.bak-$stamp"; fi
  ln -s "$rules" "$1"
}
link "$HOME/.codex/AGENTS.md"    # Codex, T3 Code
link "$HOME/.claude/CLAUDE.md"   # Claude Code
link "$HOME/.gemini/GEMINI.md"   # Antigravity, Gemini CLI

# Grok Build and Cursor CLI have no global rules file, so a session-start hook loads the rules.
hooks="$HOME/.cursor/hooks.json"
if ! command -v jq >/dev/null; then
  echo "jq is missing: Grok Build / Cursor CLI not connected. Install jq and run this again."
elif ! grep -qs "global-config/AGENTS.md" "$hooks"; then
  mkdir -p "$HOME/.cursor"
  if [ -s "$hooks" ]; then cp "$hooks" "$hooks.bak-$stamp"; else echo '{"version":1,"hooks":{}}' > "$hooks"; fi
  cmd="$(command -v jq) -Rs '{additional_context: (\"My global rules:\\n\" + .)}' '$rules'"
  new=$(jq --arg c "$cmd" '.hooks.sessionStart += [{command: $c, timeout: 10}]' "$hooks")
  printf '%s\n' "$new" > "$hooks"
fi

# Pull changes from GitHub every 5 minutes.
if [ "$(uname)" = Darwin ]; then
  label=com.monday.global-config-sync
  plist="$HOME/Library/LaunchAgents/$label.plist"
  mkdir -p "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
  cat > "$plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>Label</key><string>$label</string>
<key>ProgramArguments</key><array><string>/usr/bin/git</string><string>-C</string><string>$repo</string><string>pull</string><string>--ff-only</string><string>--quiet</string></array>
<key>RunAtLoad</key><true/>
<key>StartInterval</key><integer>300</integer>
<key>StandardOutPath</key><string>$HOME/Library/Logs/global-config-sync.log</string>
<key>StandardErrorPath</key><string>$HOME/Library/Logs/global-config-sync.log</string>
</dict></plist>
P
  launchctl bootout "gui/$(id -u)/$label" 2>/dev/null || true
  sleep 1
  launchctl bootstrap "gui/$(id -u)" "$plist"
elif command -v crontab >/dev/null; then
  { crontab -l 2>/dev/null | grep -v "global-config pull" || true
    echo "*/5 * * * * git -C $repo pull --ff-only --quiet"; } | crontab -
else
  echo "No crontab: run 'git -C $repo pull' yourself to get updates."
fi

echo "Done. New AI sessions on this computer now use $rules"
