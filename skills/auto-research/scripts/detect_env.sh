#!/usr/bin/bash
# detect_env.sh — Detect Codex and Git availability
# Usage: source scripts/detect_env.sh
# Sets: HAS_CODEX, HAS_GIT, CODEX_VERSION, GIT_REMOTE

HAS_CODEX="false"
CODEX_VERSION=""
if which codex >/dev/null 2>&1; then
    HAS_CODEX="true"
    CODEX_VERSION=$(codex --version 2>/dev/null || echo "unknown")
elif [ -d "$HOME/.claude/plugins/cache/openai-codex" ]; then
    HAS_CODEX="true"
    CODEX_VERSION="plugin-only"
fi

HAS_GIT="false"
GIT_REMOTE=""
GIT_BRANCH=""
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    GIT_REMOTE=$(git remote get-url origin 2>/dev/null || echo "")
    if [ -n "$GIT_REMOTE" ]; then
        HAS_GIT="true"
        GIT_BRANCH=$(git branch --show-current 2>/dev/null || echo "main")
    fi
fi

echo "=== Environment Detection ==="
echo "  Codex:  $HAS_CODEX ($CODEX_VERSION)"
echo "  Git:    $HAS_GIT ($GIT_REMOTE) branch=$GIT_BRANCH"
echo "==========================="
