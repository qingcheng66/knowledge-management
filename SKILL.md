---
name: knowledge-management
description: 将零散笔记/对话整理为 Agent 可读的结构化 Wiki（LLM Wiki 规范 + Obsidian 编辑器共享同一批 .md 文件）
---

# 知识管理 Wiki 搭建

*将个人学习笔记、对话记录、项目经验整理为结构化的本地 Wiki，Agent 可通过 `index.md` 快速定位知识。*

## 触发条件

- 用户要求整理零散笔记/日记/文档
- 用户想搭建个人知识库/Wiki
- 用户说"帮我整理这些内容"
- 用户想把对话中学到的东西沉淀下来

## 核心原则

**同一批 .md 文件，两个客户端：**
- Hermes/Claude Code 自动读写（Agent 端）
- Obsidian 手动浏览编辑（人端）

不需要 Notion——Agent 读 Notion 要调 API（慢、费 token、离线不可用）。纯本地 .md 文件最快。

## 目录结构

```
~/knowledge/
├── SCHEMA.md              ← 写作规范（frontmatter 标签、文件大小、链接规则、分类决策树）
├── home.md                ← 全局目录（不是 index.md）
├── log.md                 ← 操作日志
├── inbox/                 ← 待消化的零散内容
├── concepts/              ← 概念/方法/理论
│   ├── concepts-toc.md    ← 概念分组索引（不是 index.md）
│   ├── llm/               ← LLM/ML 原理
│   ├── knowledge/         ← 知识管理
│   ├── testing/           ← 测试方法论
│   └── content/           ← 内容创作
├── tools/                 ← 工具/平台/产品
│   ├── tools-toc.md       ← 工具分组索引（不是 index.md）
│   ├── ai-dev/            ← AI 编程工具
│   ├── content/           ← 内容创作工具
│   ├── testing/           ← 测试工具
│   ├── deploy/            ← 部署/运维
│   └── models/            ← 模型平台
├── guides/                ← 教程/工作流（step-by-step 操作指南）
│   └── guides-toc.md      ← 教程索引
├── projects/              ← 项目专属（每个项目一个子目录）
└── career/                ← 求职/学习/职业规划
    └── career-toc.md      ← 职业索引
```

> 关键原则：全局首页叫 `home.md`，section 索引叫 `*-toc.md`，不是 `index.md`。避免 3D 图谱/侧边栏中多个"index"名称冲突。每个分类目录里文件超过 ~10 个就按主题拆子目录。子目录名全小写连字符。

## 每个页面规范

```yaml
---
type: concept | tool | project | comparison | guide | toc
tags: [标签1, 标签2]
confidence: high | medium | low
updated: YYYY-MM-DD
---
```

- 文件名：全小写 + 连字符（`prompt-caching.md`）
- 单文件 **不超过 500 行**（防止膨胀）
- 必须包含：标题、一句话概述、核心内容、相关页面链接区
- 用 `[[文件名]]` 做双向链接

## 目录结构（当前）

```
~/knowledge/
├── SCHEMA.md              ← 写作规范（权威来源）
├── home.md                ← 全局目录（不是 index.md）
├── log.md                 ← 操作日志（每次改动后必须记录）
├── concepts/              ← 概念/方法论
│   └── concepts-toc.md    ← 概念索引（不是 index.md）
├── tools/                 ← 工具/平台
│   └── tools-toc.md       ← 工具索引
├── guides/                ← 教程/工作流
│   └── guides-toc.md      ← 教程索引
├── projects/              ← 项目专属（每个项目一个子目录）
├── career/                ← 求职/学习
│   └── career-toc.md      ← 职业索引
└── inbox/                 ← 待消化
```

> 关键区别：全局首页叫 `home.md`，section 索引叫 `*-toc.md`，不是 `index.md`。避免 3D 图谱中多个"index"名称冲突。

## 工作流

### 写入 Checklist（最重要）

新增或更新页面后，按顺序执行：

- [ ] 写入 .md 文件到正确的子目录
- [ ] 更新该分类的 toc 文件（concepts/concepts-toc.md 或 tools/tools-toc.md 等）
- [ ] 更新全局 home.md
- [ ] 在 log.md 记录操作
- [ ] 确认 frontmatter type 正确
- [ ] 确认至少有 2 个 `[[相关链接]]`

### 触发模式（当前实际使用方式）

用户口头触发，Hermes 执行：

1. 用户说「把这个写进 wiki」或「记到 wiki」
2. Hermes 精炼内容（不照搬对话原文/ASCII 表/日志）
3. 用 SCHEMA.md 分类决策树判断归属
4. 写入对应子目录 → 更新 toc → 更新 home.md → 记 log

### 从零搭建
1. 创建 `~/knowledge/` + 分类目录 + 主题子目录
2. 写 `SCHEMA.md`（含分类决策树、frontmatter 规范、链接规则）
3. 分析源材料 → 用决策树判断每个知识点的归属 → 写入对应子目录
4. 生成各分类 `-toc.md`（concepts-toc.md、tools-toc.md、guides-toc.md、career-toc.md）
5. 生成全局 `home.md`（分组摘要表，链接到各 toc）
6. 生成 `log.md`（初始化记录）
7. 验证：模拟 Agent 查询路径（读 home.md → 定位 toc → 读具体页面）

### 日常追加
- 用户说"把这个写进 Wiki" → 用 SCHEMA.md 分类决策树判断归属 → 写入对应子目录 → 更新该分类的 toc + home.md + log.md
- 零散想法先扔 `inbox/`，有空再消化

### 新增页面后验证（关键步骤）

新增页面后，用 HTTP 确认所有 `[[wikilinks]]` 在 Wiki 服务器上可达：

```bash
# 提取所有唯一链接并逐个验证
cd ~/knowledge
grep -rn '\[\[[^]]\+\]\]' --include='*.md' . 2>/dev/null \
  | grep -v 'venv/' \
  | sed 's/.*\[\[\([^]]*\)\]\].*/\1/' \
  | sort -u \
  | while read link; do
      code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 2 "http://localhost:8002/$link" 2>/dev/null)
      [ "$code" != "200" ] && echo "❌ HTTP $code  [[$link]]"
    done
echo "✅ 验证完成"
```

不用 grep -P（macOS 不支持），用 sed 提取链接文本。

### 根节点权重重构（周期性）

*随着知识库增长，home.md 各分区的排列顺序应按使用频率而非创建时间重新编排，确保 Agent 一眼定位最活跃的部分。*

#### 触发条件

- 用户说"重构权重"、"重新编排根节点"、"调整 home.md 结构"
- 知识库新增 3+ 节点后（项目/工具/概念）
- Agent 发现当前 home.md 的排列已与日常访问模式脱节

#### 权重评估维度

| 维度 | 说明 | 示例 |
|------|------|------|
| **开发活跃度** | 用户当前正在做的项目 | blog 新建项目 → 置顶 🔥 |
| **使用频率** | 日常还是偶尔查阅 | Docker/Claude Code 每日用 → #2 🛠️ |
| **知识沉淀度** | 成熟度（新建/活跃/维护/参考） | 旧项目维护中 → 黄金区 |
| **季节性** | 当前是否值求职季/考试季 | career 求职季提权 |
| **页面数** | 单页 vs 多页分区 | 1 页的指南区压缩，少占视觉空间 |

#### 重构步骤

1. **收集现状** — 读 home.md 和各级 toc 文件，列出所有分区
2. **按权重排序** — 🔥 项目 > 🛠️ 工具 > 📖 概念 > 📚 教程 > 🎯 职业 > 📥 待消化
3. **添加高频路径** — 提取最常用的 5-8 个页面的快捷入口放顶部 (`> ⭐ 高频路径：[[page1]] · [[page2]] ...`)
4. **增强分区信息密度** — 对权重高的分区增加额外列（状态、权重评分、标签）
   - 项目区：加 `状态` 列（🆕 新建/🟢 活跃/🟡 维护/🔵 参考）
   - 工具/概念：加 `权重` 列（⭐⭐⭐ 高频/⭐⭐ 常用/⭐ 偶尔）
5. **压缩低权分区** — 页面少的指南/职业区用紧凑格式（单表无分组）
6. **更新 meta** — 修改 `updated` 字段为当天

#### 典型输出结构

```markdown
> ⭐ **高频路径**：[[page1]] · [[page2]] · [[page3]]
---
## 🔥 项目 (projects/) — 活跃开发中
| 页面 | 摘要 | 状态 |
## 🛠️ 工具 (tools/) — 日常高频
| 分组 | 页面数 | 权重 |
## 📖 概念 (concepts/) — 知识沉淀
| 分组 | 页面数 | 权重 |
## 📚 教程 (guides/)
| 页面 | 摘要 |
## 🎯 职业 (career/)
| 页面 | 摘要 |
## 📥 待消化 (inbox/)
> 更新: YYYY-MM-DD
```

> 完整案例参见 `references/root-node-restructure.md`

### Agent 查询
1. `read_file home.md` 查看全局目录（~50 行，极低成本）
2. 按需读各 section toc（`concepts-toc.md`, `tools-toc.md` 等）
3. `read_file 目标页面` 获取详细内容（30-68 行）
4. 总摄入 ~100 行即可获取精准上下文

## 用户偏好

- 中文内容，直接简洁
- 不引入 Notion 等中间层——纯 .md + Obsidian 就够
- 页面要短（<100 行），Agent 读取成本低

## 常见陷阱

- 不要把对话原文（ASCII 表格、搜索日志、工具输出格式）直接塞 Wiki——精炼后再写入
- 不要一个文件塞多个主题——一个文件一个概念/tool/project
- 不要链接到 `inbox/`
- 不要用 Notion 做中间存储——Agent 读 Notion 慢、费 token、离线不可用
- **不要把所有文件平铺在一个目录里**：concepts/ 或 tools/ 超过 ~10 个文件就必须按主题拆子目录（如 concepts/llm/、tools/deploy/），否则 Agent 查询时线性扫描成本高、新人打开 Obsidian 也找不到东西
- **GitHub 项目不要 clone 到 knowledge/ 下**：knowledge/ 纯作知识库，项目代码应该 clone 到 ~/<project-name>（如 ~/blog），projects/<name>/ 只放项目的 Wiki 文档。
- **项目入口页必须用 `<project-name>.md`，不是 `index.md`**：Wiki 服务器（wiki_server.py）通过短名（`slug.split('/')[-1]`）解析 `[[links]]`。`projects/blog/index.md` 的短名是 `index` 而非 `blog`，导致 `[[blog]]` 404。必须是 `projects/blog/blog.md`，短名才是 `blog`。同类：`projects/shuatiwuyou/shuatiwuyou.md`、`projects/uhh-mall/uhh-mall.md`。
- **`[[parent/child]]` 路径式链接永远不可达**：Wiki 服务器的 `wikilink` 转换只查短名映射（`short_to_full.get(target, target)`），`[[shuatiwuyou/bugs]]` 查找短名 `shuatiwuyou/bugs` 找不到（实际短名是 `bugs`），降级为原文生成 `<a href="/shuatiwuyou/bugs">`，然后服务器在 `short_to_full` 中也找不到 slug→404。必须用纯短名 `[[bugs]]`。同理不写 `[[uhh-mall/deployment]]` 而写 `[[deployment]]`。
- **macOS 后台进程找不到 pip 安装的模块**：`pip3 install markdown` 安装后，后台子进程（`python3 wiki_server.py &`）可能找不到 markdown。用完整路径启动：`/Library/Developer/CommandLineTools/usr/bin/python3 wiki_server.py &`。始终写 `start.sh` 脚本（PID 锁 + 完整 Python 路径）而非裸 `python3 ... &`
- **Wiki 服务器被 SIGKILL**：后台进程可能被系统回收（exit -9）。用 `start.sh` 重启即可（PID 锁会跳过已在运行的实例）。验证：`curl -s -o /dev/null -w "%{http_code}" http://localhost:8002/`
- **start.sh PID 文件可能残留死进程**：进程被 kill -9 或系统回收后，`.wiki-server.pid` 文件仍在但进程已死。`start.sh` 的 `kill -0` 返回非零却假设进程存活 → 不会启动新进程。但此时端口实际空闲。解决：删除 PID 文件后重新运行 `start.sh`，或用 `lsof -i :8002` 确认端口状态。

## Wiki 质量审计（节点审查与重命名）

*定期或新增节点后，从多维度审查每个知识节点的质量，确保文件名、type、目录、链接网络与实际内容一致。*

### 触发条件

- 用户要求"重命名节点"、"整理 wiki"、"审查 wiki 结构"
- 知识库规模增长（>20 个非项目页面）后需做结构性审查
- 发现孤点（被引用 <2 次的页面）

### 六维审计维度

每个节点从以下 6 个维度交叉检查：

| 维度 | 检查内容 | 典型问题 |
|------|---------|---------|
| **文件名** | 是否准确概括内容核心 | 太泛（`claude-code`→只讲配置）、只覆盖内容一半（`deepseek-vision-analysis`→缺"Hermes"和"方案"） |
| **标题** (frontmatter+heading) | 文件名是否与标题一致 | 标题比文件名更精确（`search-apis` vs "AI 友好搜索 API"） |
| **type** | 是否与目录和内容匹配 | `type=project` 但不在 `projects/` 下；career 下其他都是 concept 但某页是 tool |
| **目录位置** | 是否放在正确的主题分类下 | 配置指南误放 `concepts/llm/` 而不在 `tools/` 下 |
| **链接关系** | 出链数量 + 入链数量 + 双向链接完整性 | 孤点（0 出链/0 入链）、单链（<2 条要求） |
| **内容粒度** | 是否只覆盖单一主题，不超 500 行 | 一个文件塞多个主题 |

### 优先级分类

```
P0 — 文件名 ≠ 内容（实质性错位）
     文件名无法正确反映内容，或 type/目录与内容矛盾
     → 必须改

P1 — type 与目录不一致
     同组其他节点 type 一致，唯一不一致的那页
     → 应当改

P2 — 文件名丢失精确信息
     标题比文件名更精确，但内容方向正确
     → 建议改

P3 — 孤点/链接网络不完整
     出链 <2 或入链为 0，或节点不在任何自然簇中
     → 补链接或考虑删除
```

### 关系簇分析法

绘制节点间的双向链接关系，识别自然形成的主题簇：

```
簇 A:   page1 ↔ page2 ↔ page3
簇 B:   page4 ↔ page5
孤点:   page6（不在任何簇中）
```

每个簇应有 3+ 节点、交叉链接稠密。游离节点要么是簇边界（需加链接入群），要么是冗余节点（考虑删除）。

### 审计工作流

1. **查看项目现状** — `ls -laR` 或 `find . -name '*.md' | sort`，确认当前文件树；`git status` 看是否有未提交变更。不要在了解现状前就开始分析。
2. **列出所有节点** — `find ~/knowledge -name '*.md'`（排除 venv/ 和 projects/ 外部项目）
3. **读取全局目录** — `home.md`（或旧名 `index.md`）获取当前分类和摘要
4. **逐节点检查** — 对每个节点：读 frontmatter(type, tags) + 标题 + 首 10 行内容 → 对照文件名和目录位置 → 查引用了它的页面和它引用的页面。**特别注意 `index.md` 类文件**——它们可能在 3D 图/侧边栏中摊平显示为重复的"index"，需一并纳入重命名范围
5. **绘制簇图谱** — 标记所有 `[[文件名]]` 双向链接，画出关系簇
6. **排优先级** — 按 P0→P3 排序问题
7. **执行修改** — 按优先级逐个处理：改名 → 更新所有 `[[旧名]]` 为 `[[新名]]` → 修正 type → 补链接 → 补全簇间交叉引用
8. **更新索引** — 全局 `home.md` + 各分类 toc 文件更新引用
9. **收尾验证** — 按以下 checklist 逐项确认：
   - 旧文件名零残留：`grep -rn '\[\[旧名\]\]' --include='*.md' ~/knowledge/ | grep -v venv/`
   - Frontmatter 完整性：所有页面有 type + tags + updated（外部项目 README 可豁免）
   - 链接 ≥2 条：排除 toc 页后，每个节点至少 2 条出链
   - log.md 已记录操作：含具体变更清单，不模糊
   - toc 页 type=toc 且在 API/图谱中不暴露（如果是 wiki_server，确认过滤逻辑已更新）
10. **记日志** — 在 log.md 记录每项变更（用结构化格式，不要段落式描述）

### 常见审计发现

- **孤点原因**：新节点创建后未加相关链接，或内容太特殊无交叉引用价值
- **type 漂移**：页面内容扩展后未同步更新 frontmatter type
- **文件名萎缩**：创建时命名准确，后续内容追加后文件名不再覆盖全部内容
- **目录错位**：配置/操作类内容误放 concepts/（属 tools/ 或 guides/），概念文章误放 tools/
- **index 命名冲突**：多个子目录各有一个 `index.md`，在 3D 力导向图/侧边栏摊平显示时全部显示为"index"，完全不可区分。**审计时应同步重命名所有 index.md 为描述性名称**（如 `concepts-toc.md`、`tools-toc.md`、`home.md`），而非保留文件名依赖目录路径做区分的假象。

### 重命名执行与验证

改名后必须全局替换旧引用，然后用以下命令验证零残留：

```bash
# 检查旧名是否还有残留（macOS: 用 -E 代替 -P）
for old in old-name-1 old-name-2; do
  count=$(grep -rn "\[\[$old\]\]" --include='*.md' ~/knowledge/ 2>/dev/null | grep -v 'venv/' | wc -l | tr -d ' ')
  [ "$count" -gt 0 ] && echo "❌ 残留: $count 处" || echo "✅ 已全部替换"
done
```

> **macOS 注意**：`grep -P`（Perl 正则）在 macOS 上不支持。链接计数用 `grep -oE '\[\[[^]]+\]\]'`。

### 审计结果展示规范

向用户展示审计结果时，**对每个节点使用结构化维度表**，不要用段落式描述。标准格式：

```
### 节点名
| 维度 | 当前 | 问题 |
|------|------|------|
| 文件名 | xxx | 问题描述 |
| 标题 | xxx | 是否一致 |
| type | xxx | 是否匹配 |
| 目录 | xxx | 是否合适 |
| 链接 | N 出 + M 入 | 是否孤点 |
| **结论** | → 建议操作 | |
```

优先级排序使用 P0-P3 体系，整体用表格汇总覆盖范围。用户习惯直接复制分析结果给 Claude Code 执行，所以分析要**可复制粘贴、零歧义**。

当用户第一次给出的分析不够完整时（如遗漏 index.md 的命名冲突），他们会要求"重新整理"——此时**不要增量补充，直接输出完整版**。把上一次的分析当成不存在，从头输出一份包含所有发现的整合版。用户不接受"刚才说的 X 基础上加个 Y"这种模式。这与「用户偏好」中的"直接简洁"一致。

## Obsidian 集成

```bash
# 安装（macOS）
brew install --cask obsidian

# 打开 Obsidian → "Open folder as vault" → 选 ~/knowledge/
# 即可看到关系图谱中 concepts ↔ tools 的交叉引用
# Cmd+G 打开 Graph View
```

## 合并外部项目 Wiki（分支模式）

来自其他机器或第三方的 LLM Wiki（通常打包为 .zip），作为参考分支导入：

```
~/knowledge/projects/<project-name>/
├── index.md           ← 入口页，链接到 wiki/ 子目录
├── wiki/              ← 原始 LLM Wiki（保留自己的 index.md/SCHEMA.md/log.md）
├── wiki_server.py     ← 如果项目自带 3D 可视化服务
├── wiki-3d-lib.js     ← 3D 渲染库
└── README.md
```

> 外部 Wiki 是独立子 Wiki——保留内部结构，父级知识库只引用入口。后续可能不再更新，作为参考资料保留。

### 合并步骤

1. `unzip -l xxx.zip` 查看结构
2. `cp -r` 整个 wiki 目录到 `projects/<name>/wiki/`
3. 同时复制 `wiki_server.py` / `wiki-3d-lib.js`（如有）
4. 写 `projects/<name>/index.md` 作为入口（含简介 + 指向 wiki/ 子页面的链接 + 启动命令）
5. 在父级 `index.md` 项目区加一行链接
6. 在 `log.md` 记录合并操作
7. 如需启动 3D 可视化：`pip3 install markdown && python3 wiki_server.py`

## 3D Wiki 可视化

部分项目 Wiki 自带 `wiki_server.py`（基于 3d-force-graph）：

```bash
cd ~/knowledge/projects/<project>
pip3 install markdown
python3 wiki_server.py &
# → http://localhost:8001/     2D 索引
# → http://localhost:8001/3d   3D 力导向图
```

> wiki_server.py 的 WIKI_ROOT 是 `Path(__file__).parent / 'wiki'`——必须和 wiki/ 目录放在同一级。

### 为知识库根目录自建 2D+3D 可视化

如果想让 `~/knowledge/` 本身（不是项目子目录）也有 Web 可视化，需要适配一份 wiki_server.py：

1. 从已有项目复制 `wiki_server.py` + `wiki-3d-lib.js` 到 `~/knowledge/`
2. 修改三个地方：
   - `WIKI_ROOT = Path(__file__).parent`（去掉 `/ 'wiki'`）
   - `PORT = 8002`（避免和其他项目 Wiki 冲突）
   - `TYPE_COLORS` 添加 `'tool': '#3B82F6'`, `'project': '#8B5CF6'` 等
3. 添加回退 wikilink 提取逻辑——从正文 `[[link]]` 匹配（参见 `references/wiki-server.md`）
4. 安装依赖和启动时注意：`pip3 install markdown` 可能只对当前 shell 可见，后台子进程可能找不到。启动时用完整 Python 路径：`/Library/Developer/CommandLineTools/usr/bin/python3 wiki_server.py &`
5. 写一个 `start.sh` 脚本（加 PID 锁防止重复启动）

## 支持文件

- `references/SCHEMA-template.md` — 完整的 SCHEMA.md 模板，复制到新 Wiki 根目录
- `references/wiki-server.md` — 3D Wiki 服务器快速参考（依赖、端口、结构、根级适配）
- `references/node-audit-rename-log.md` — 节点审计重命名的实际案例记录（含完整的 6 维分析矩阵、孤点修复策略、收尾验证命令、macOS 注意事项）
- `references/link-audit-recipe.md` — Wikilink 全量 HTTP 审计方案（提取 → 验证 → 修复命令 + 实际案例）
- `references/root-node-restructure.md` — home.md 根节点权重重构的完整案例

> 更新: 2026-07-19
