#!/bin/bash
# ============================================================
#  cycle-wiki 本地预览脚本
#  用法: ./scripts/preview.sh [端口号]
#  默认端口: 8080
# ============================================================
set -e
cd "$(dirname "$0")/.."

PORT="${1:-8080}"

echo "🔍 本地预览: http://localhost:${PORT}"
echo "   按 Ctrl+C 停止"
echo ""

python3 -m http.server "$PORT"