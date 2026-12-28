#!/bin/bash
# ============================================================
#  cycle-wiki 一键推送脚本
#  用法: ./scripts/push.sh [提交信息]
#  示例: ./scripts/push.sh "新增 3 条问答"
# ============================================================
set -e
cd "$(dirname "$0")/.."

# ── 提交信息（默认带时间戳）─
if [ -n "$1" ]; then
    MSG="$1"
else
    MSG="更新问答知识库 ($(date +%Y-%m-%d))"
fi

echo "📦 暂存所有变更..."
git add .

echo "📝 提交: ${MSG}"
git commit -m "$MSG"

echo "🚀 推送到 origin/main..."
git push origin main

echo ""
echo "✅ 推送完成！等待 GitHub Pages 自动部署 (约 1 分钟)"
echo "   https://lisa-hah.github.io/cycle-wiki/"