#!/bin/bash
# Claude Code の個人設定 (CLAUDE.md, settings.json, hooks, agents, skills) を
# private リポジトリ (github.com/hironeko/claude-config) からクローンし、
# GNU Stow で ~/.claude にリンクする。
#
# 機密情報(credentials, session履歴, plugin同期データ等)は対象外で、
# このリポジトリにもclaude-config側にも含まれない。

set -e

source "$(dirname "$0")/common.sh"

print_header "Claude Code 個人設定のセットアップ"

CLAUDE_CONFIG_DIR="$HOME/claude-config"
CLAUDE_CONFIG_REPO="git@github.com:hironeko/claude-config.git"

if [ -d "$CLAUDE_CONFIG_DIR" ]; then
    log_warning "claude-config は既にクローン済みです ($CLAUDE_CONFIG_DIR)"
else
    log_info "private リポジトリ claude-config をクローン中..."
    git clone "$CLAUDE_CONFIG_REPO" "$CLAUDE_CONFIG_DIR"
    log_success "claude-config をクローンしました"
fi

if ! command_exists stow; then
    log_error "GNU Stow がインストールされていません (brew install stow)"
    exit 1
fi

(cd "$CLAUDE_CONFIG_DIR" && stow claude)
log_success "~/.claude に CLAUDE.md / settings.json / hooks / agents / skills をリンクしました"
