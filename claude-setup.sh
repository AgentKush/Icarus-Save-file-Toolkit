#!/bin/bash
# Claude Code Web Session Bootstrap
# Run at the start of any session to set up plugins & guidelines.
#
# Usage (paste into any session):
#   curl -sL https://raw.githubusercontent.com/AgentKush/Icarus-Save-file-Toolkit/main/claude-setup.sh | bash
#
# What this does:
#   1. Installs claude-mem (automatic memory across sessions)
#   2. Installs/updates andrej-karpathy-skills to the latest upstream version
#   3. Adds the latest Karpathy guidelines to the current project's CLAUDE.md

echo "=== Claude Code Web Session Bootstrap ==="

# --- 1. claude-mem ---
echo "[1/3] Installing claude-mem..."
npx -y claude-mem install --setup defer >/dev/null 2>&1
claude plugin marketplace add thedotmack/claude-mem >/dev/null 2>&1
claude plugin install claude-mem@thedotmack >/dev/null 2>&1

# --- 2. andrej-karpathy-skills (always pulls latest) ---
echo "[2/3] Installing andrej-karpathy-skills..."
claude plugin marketplace add forrestchang/andrej-karpathy-skills >/dev/null 2>&1
claude plugin marketplace update karpathy-skills >/dev/null 2>&1
claude plugin install andrej-karpathy-skills@karpathy-skills >/dev/null 2>&1
claude plugin update andrej-karpathy-skills@karpathy-skills >/dev/null 2>&1

# --- 3. Karpathy guidelines in project CLAUDE.md ---
echo "[3/3] Checking project CLAUDE.md..."
UPSTREAM="$HOME/.claude/plugins/marketplaces/karpathy-skills/CLAUDE.md"
if grep -q "## Karpathy Guidelines" CLAUDE.md 2>/dev/null; then
  echo "  Already present, skipping."
elif [ -f "$UPSTREAM" ]; then
  # Upstream headings shifted down one level to nest under "## Karpathy Guidelines"
  { echo; echo "## Karpathy Guidelines"; echo; tail -n +3 "$UPSTREAM" | sed 's/^## /### /'; } >> CLAUDE.md
  echo "  Added to CLAUDE.md."
else
  echo "  Upstream guidelines not found, skipping."
fi

claude plugin list 2>/dev/null | grep -A3 -E 'claude-mem@|karpathy'
echo "Done."
