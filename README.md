# Fetchkin orchestra for Claude Code

How our Claude Code splits work: Opus runs the chat and hands jobs to helpers (Haiku fetches, Sonnet looks things up, Opus writes and QAs).

Install once (Terminal):

    curl -fsSL https://raw.githubusercontent.com/fetchkin/claude-orchestra/main/install.sh | bash

Then restart Claude Code. From then on, every Claude Code start pulls the latest version, so rule changes pushed here apply automatically. Your own ~/.claude/CLAUDE.md and settings are kept (backup made).
