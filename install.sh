#!/usr/bin/env bash
# mermaid-lint skill 安装脚本
# 将仓库中的 skill 同步到 ~/.claude/skills/ 目录

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS_DIR="$HOME/.claude/skills"

mkdir -p "$SKILLS_DIR"

for skill_dir in "$SCRIPT_DIR"/skills/*/; do
    skill_name="$(basename "$skill_dir")"
    target="$SKILLS_DIR/$skill_name"

    if [ -L "$target" ]; then
        rm "$target"
        echo "已移除旧链接: $target"
    elif [ -d "$target" ]; then
        rm -rf "$target"
        echo "已移除旧目录: $target"
    fi

    ln -s "$skill_dir" "$target"
    echo "已链接: $skill_name -> $skill_dir"
done

echo ""
echo "安装完成。skill 列表:"
ls -1 "$SKILLS_DIR"
