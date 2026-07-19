# 知识库写作规范

本文件定义 `~/knowledge/` 的写作和结构规范。所有 Agent 和人在写入新知识时都需遵守。

## 目录结构

```
~/knowledge/
├── SCHEMA.md          ← 本文件
├── index.md           ← 全局目录（分组摘要表，链接到各 section index）
├── log.md             ← 操作日志
├── inbox/             ← 待消化的零散内容
├── concepts/          ← 概念/方法/理论
│   ├── index.md       ← 概念分组索引
│   ├── llm/           ← LLM/ML 原理
│   ├── knowledge/     ← 知识管理
│   ├── testing/       ← 测试方法论
│   └── content/       ← 内容创作
├── tools/             ← 工具/平台/产品
│   ├── index.md       ← 工具分组索引
│   ├── ai-dev/        ← AI 编程工具
│   ├── content/       ← 内容创作工具
│   ├── testing/       ← 测试工具
│   ├── deploy/        ← 部署/运维
│   └── models/        ← 模型平台
├── guides/            ← 教程/工作流（step-by-step 操作指南）
│   └── index.md       ← 教程索引
├── projects/          ← 项目专属知识（每个项目一个子目录）
└── career/            ← 求职/学习/职业规划
    └── index.md       ← 职业索引
```

## 页面写作规范

### 必须包含
1. 标题（H1）：文件名去掉 .md 的原文
2. 一句话概述（标题下方斜体）
3. 核心内容：代码块要标注语言
4. 相关页面区（## 相关）：至少 2 个双向链接（同组 1 个 + 跨组 1 个）
5. 最后更新时间：`> 更新: YYYY-MM-DD`

### 文件命名
- 全小写，连字符分隔：`prompt-caching.md`
- 一个文件一个主题，**不超过 500 行**
- 文件名全局唯一，wikilink 只用文件名不看路径

### 标签（写在本文第一行）
```yaml
---
type: concept | tool | project | comparison | guide
tags: [标签1, 标签2]
confidence: high | medium | low
updated: YYYY-MM-DD
---
```

## 链接规则
- 用 `[[文件名]]` 做双向链接（不含路径和 .md）
- 每页至少链接 2 个其他页面（同组 1 个 + 跨组 1 个）
- 不要链接到 `inbox/`
- 同组内互相链接优先

## 分类决策树

新内容进来时，按以下顺序判断归属：

```
是教程/工作流/操作步骤？
├── 是 → guides/
└── 否 → 是概念/方法论？
          ├── 是 → concepts/ → 按主题选子目录
          └── 否 → 是工具/产品？
                    ├── 是 → tools/ → 按用途选子目录
                    └── 否 → 是项目专属？
                              ├── 是 → projects/<name>/
                              └── 否 → 是求职/学习？
                                        ├── 是 → career/
                                        └── 否 → inbox/
```

## Agent 行为
- 新增页面：判断类型 → 写入对应子目录 → 更新各级 index.md → 记入 log.md
- 更新页面：修改内容 → 更新 frontmatter 的 `updated` → 记入 log.md
- 查询页面：先读 concepts/index.md 或 tools/index.md 定位分组 → 再读具体页面
- 定期扫描孤点页面（少于 2 个 inbound 链接的页面）
