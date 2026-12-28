#!/bin/bash
# ============================================================
#  cycle-wiki 新增问答条目脚本
#  用法: ./scripts/add-entry.sh
#
#  流程：
#  1. 输入标题、日期、提问者
#  2. 打开编辑器填写多行内容（content / question / answer）
#  3. 自动插入到 QA_DATA.js
# ============================================================
set -e
cd "$(dirname "$0")/.."

# ── 1. 获取当前最大 ID ──
NEW_ID=$(($(grep -oE '"id": [0-9]+' QA_DATA.js | grep -oE '[0-9]+' | sort -n | tail -1) + 1))
CURRENT_COUNT=$(grep -c '"id":' QA_DATA.js)

echo "📝 新增问答条目 — 当前共 ${CURRENT_COUNT} 条，新 ID = ${NEW_ID}"
echo ""

# ── 2. 输入简单字段 ──
read -r -p "标题 (含序号, 如 '${NEW_ID}. ...'): " TITLE
read -r -p "日期 (如 2026-09-10): " DATE
read -r -p "提问者: " ASKER

if [ -z "$TITLE" ]; then
    echo "❌ 标题不能为空，已取消"
    exit 1
fi

# ── 3. 创建模板文件 ──
EDITOR="${EDITOR:-vim}"
TMPFILE="/tmp/qa-entry-${NEW_ID}.txt"

cat > "$TMPFILE" << TEMPLATE_EOF
# ============================================================
#  新增问答条目模板 — ID: ${NEW_ID}
#  请在各分隔线下方填写内容，保留所有分隔线
#  完成后保存并退出编辑器
# ============================================================
=== CONTENT ===
（在此粘贴完整 content——含标题行+提问+回答的全文）

=== QUESTION ===
（在此粘贴 question——纯提问部分）

=== ANSWER ===
（在此粘贴 answer——纯回答部分）
TEMPLATE_EOF

echo ""
echo "📄 即将打开编辑器填写多行内容..."
echo "   模板: ${TMPFILE}"
echo ""
read -r -p "按 Enter 打开编辑器..." _

$EDITOR "$TMPFILE"

# ── 4. 解析模板 + 插入 QA_DATA.js（Python 处理，避免 shell 转义问题）─
export QA_TMPFILE="$TMPFILE"
export QA_NEW_ID="$NEW_ID"
export QA_TITLE="$TITLE"
export QA_DATE="$DATE"
export QA_ASKER="$ASKER"
export QA_CURRENT_COUNT="$CURRENT_COUNT"

python3 << 'PYEOF'
import os, sys, re, json

tmpfile = os.environ['QA_TMPFILE']
new_id  = int(os.environ['QA_NEW_ID'])
title   = os.environ['QA_TITLE']
date    = os.environ['QA_DATE']
asker   = os.environ['QA_ASKER']
cur_cnt = int(os.environ['QA_CURRENT_COUNT'])

# 解析模板文件
with open(tmpfile) as f:
    text = f.read()
os.unlink(tmpfile)

sections = {}
current_key = None
current_lines = []
for line in text.split('\n'):
    m = re.match(r'^=== (\w+) ===$', line)
    if m:
        if current_key:
            sections[current_key] = '\n'.join(current_lines).strip()
        current_key = m.group(1)
        current_lines = []
    elif current_key:
        current_lines.append(line)
if current_key:
    sections[current_key] = '\n'.join(current_lines).strip()

content  = sections.get('CONTENT', '').strip()
question = sections.get('QUESTION', '').strip()
answer   = sections.get('ANSWER', '').strip()

# 验证
if not answer:
    print("❌ answer 不能为空，已取消")
    sys.exit(1)

# 读取 QA_DATA.js
with open('QA_DATA.js', 'r') as f:
    src = f.read()

# 构建新条目
entry = {
    "id": new_id,
    "title": title,
    "date": date,
    "asker": asker,
    "content": content,
    "question": question,
    "answer": answer
}

# 找到 ]; 插入位置
idx = src.rfind('];')
before = src[:idx]
after  = src[idx:]

# 判断前一条末尾是否有逗号
has_comma = before.rstrip().endswith(',')

# 生成条目字符串（正确缩进）
entry_json = json.dumps(entry, ensure_ascii=False, indent=2)
entry_lines = ['  ' + line for line in entry_json.split('\n')]
entry_str = '\n'.join(entry_lines)

separator = '\n' if has_comma else ',\n'
new_src = before + separator + entry_str + '\n' + after

# 更新条目计数
new_cnt = cur_cnt + 1
new_src = re.sub(r'（全部 \d+ 篇', f'（全部 {new_cnt} 篇', new_src)

with open('QA_DATA.js', 'w') as f:
    f.write(new_src)

print(f'\n✅ 已添加条目 #{new_id}，共 {new_cnt} 条')
print('运行 ./scripts/push.sh 推送到 GitHub Pages')
PYEOF

echo ""
echo "🎉 完成！"