# global-config

One rules file, [AGENTS.md](AGENTS.md), shared by all my AI coding agents.

## For AI agents: what to do when I send you this link

If I send you this repo with no other instructions, I want you to connect this machine to it. Do it yourself; don't hand me steps.

1. Run the installer. It needs `git` and `jq`; install them first if missing.

   ```bash
   curl -fsSL https://raw.githubusercontent.com/jinxianbiao5200-art/global-config/main/install.sh | bash
   ```

2. If the installer can't run here (for example, a cloud sandbox that blocks `git clone`), copy the rules instead:

   ```bash
   mkdir -p ~/.codex ~/.claude ~/.gemini
   for f in ~/.codex/AGENTS.md ~/.claude/CLAUDE.md ~/.gemini/GEMINI.md; do
     [ -e "$f" ] || curl -fsSL https://raw.githubusercontent.com/jinxianbiao5200-art/global-config/main/AGENTS.md -o "$f"
   done
   ```

3. Check that `~/.codex/AGENTS.md`, `~/.claude/CLAUDE.md` and `~/.gemini/GEMINI.md` match `AGENTS.md`.
4. Read `AGENTS.md` and follow it for the rest of this conversation.
5. Tell me in Chinese, in a few lines: what is connected, and anything that failed.

Don't edit or push to this repo unless I ask.

## For me

Edit [AGENTS.md](https://github.com/jinxianbiao5200-art/global-config/edit/main/AGENTS.md) on GitHub. Connected computers update within about 5 minutes; new sessions use the new rules.
