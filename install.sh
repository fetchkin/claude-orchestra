#!/bin/bash
# One-time install of the Fetchkin orchestra for Claude Code. After this, every
# Claude Code start pulls the latest version from GitHub automatically.
#   curl -fsSL https://raw.githubusercontent.com/fetchkin/claude-orchestra/main/install.sh | bash
set -e
C="$HOME/.claude"; R="$C/fetchkin-orchestra"; mkdir -p "$C/agents"
if [ -d "$R/.git" ]; then git -C "$R" pull -q; else git clone -q https://github.com/fetchkin/claude-orchestra.git "$R"; fi
# agents: link to the repo copy so updates apply on their own
for f in "$R"/agents/*.md; do ln -sf "$f" "$C/agents/$(basename "$f")"; done
# CLAUDE.md: import the repo file (existing content kept, backup made)
touch "$C/CLAUDE.md"; cp "$C/CLAUDE.md" "$C/CLAUDE.md.bak-$(date +%Y%m%d%H%M)"
grep -q "fetchkin-orchestra/ORCHESTRA.md" "$C/CLAUDE.md" || printf '\n# Fetchkin orchestra (auto-updated from GitHub)\n@~/.claude/fetchkin-orchestra/ORCHESTRA.md\n' >> "$C/CLAUDE.md"
# SessionStart hook: pull the latest rules and link any new agents (merged into existing settings)
python3 - "$C/settings.json" <<'PY'
import json,os,sys
p=sys.argv[1]; s=json.load(open(p)) if os.path.exists(p) and open(p).read().strip() else {}
cmd='R=~/.claude/fetchkin-orchestra; git -C $R pull -q --ff-only >/dev/null 2>&1; for f in $R/agents/*.md; do ln -sf $f ~/.claude/agents/; done; true'
ss=s.setdefault('hooks',{}).setdefault('SessionStart',[])
if not any('fetchkin-orchestra' in h.get('command','') for e in ss for h in e.get('hooks',[])):
    ss.append({'hooks':[{'type':'command','command':cmd,'timeout':15}]})
json.dump(s,open(p,'w'),indent=2)
PY
echo "Installed. Restart Claude Code, then ask: what helper agents and model routing do you use?"
