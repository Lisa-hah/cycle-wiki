# cycle-wiki

拙大叔的周期课问答知识库 — 基于 GitHub Pages 的静态问答站点。

在线地址: [lisa-hah.github.io/cycle-wiki](https://lisa-hah.github.io/cycle-wiki/)

## 项目结构

```
cycle-wiki/
├── index.html       # 单页应用（搜索 + 分类筛选 + 智能匹配）
├── QA_DATA.js       # 问答数据（103 条，精简字段格式）
├── README.md
└── scripts/
    ├── add-entry.sh # 交互式新增问答条目
    ├── push.sh      # 一键提交推送到 GitHub Pages
    └── preview.sh   # 本地预览
```

## 数据格式

每条记录包含 7 个字段：`id`、`title`、`date`、`asker`、`content`、`question`、`answer`。

```javascript
{
  "id": 1,
  "title": "1. 标题 (日期 | 提问者)",
  "date": "2026-09-10",
  "asker": "提问者",
  "content": "完整内容",
  "question": "纯提问",
  "answer": "纯回答"
}
```

## 快速开始

### 新增问答条目

```bash
./scripts/add-entry.sh
```

按提示输入标题、日期、提问者，然后在编辑器中粘贴 content / question / answer 内容。

### 本地预览

```bash
./scripts/preview.sh        # 默认 8080 端口
./scripts/preview.sh 3000   # 指定端口
```

浏览器打开 `http://localhost:8080` 即可预览。

### 推送到线上

```bash
./scripts/push.sh                      # 默认提交信息
./scripts/push.sh "新增 3 条问答"       # 自定义提交信息
```

推送后约 1 分钟，GitHub Pages 自动部署生效。

## 更新工作流

1. `./scripts/add-entry.sh` — 添加新内容
2. `./scripts/preview.sh` — 本地验证效果
3. `./scripts/push.sh` — 推送上线

三步完成一次知识库更新。