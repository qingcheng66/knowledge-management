# 节点审计重命名记录

> 日期: 2026-07-18 | 知识库: ~/knowledge/ | 协作模式: Hermes(分析) + Claude Code(执行)

## 六维审计发现的典型问题

### P0: 文件名 ≠ 内容

| 旧文件名 | 新文件名 | 问题本质 |
|---------|---------|---------|
| `concepts/llm/deepseek-vision-analysis.md` | `tools/models/deepseek-vision-setup.md` | "analysis"只覆盖一半内容（缺配置方案）；放在 concepts/llm/ 下不合适（属工具配置）；孤点 |
| `tools/ai-dev/claude-code.md` | `claude-code-config.md` | "Claude Code"太泛，实际只讲配置路径+导出打包+监控 |
| `concepts/knowledge/3d-wiki.md` | `wiki-3d-force-graph.md` | "3d-wiki"听起来像"3D 版 wiki 平台"，实际是 wiki 页面的 3D 力导向图可视化；type=project 但不在 projects/ 下；孤点 |

### P1: 索引页重命名（消除 index 冲突）

当 3D 力导向图/侧边栏摊平所有文件名时，多个 `index.md` 全部显示为 "index"，完全不可区分。

| 路径 | 新名 | 说明 |
|------|------|------|
| root/index.md | `home.md` | Wiki 首页+全局目录 |
| concepts/index.md | `concepts-toc.md` | 概念索引 |
| tools/index.md | `tools-toc.md` | 工具索引 |
| career/index.md | `career-toc.md` | 职业索引 |
| guides/index.md | `guides-toc.md` | 教程索引 |
| projects/ai-ticket-platform/index.md | `ai-ticket-platform.md` | 项目入口 |
| projects/ai-ticket-platform/wiki/index.md | `ai-ticket-platform-wiki-toc.md` | 子 wiki 目录 |
| projects/shuatiwuyou/index.md | `shuatiwuyou.md` | 项目入口 |
| projects/uhh-mall/index.md | `uhh-mall.md` | 项目入口 |

### P2: 精度不足

| 旧名 | 新名 | 原因 |
|------|------|------|
| `search-apis.md` | `ai-friendly-search-apis.md` | 标题"AI 友好搜索 API"，缺"AI"前缀 |
| `free-model-platforms.md` | `free-ai-model-platforms.md` | 标题"免费 AI 模型平台"，缺"AI" |

## 孤点修复模式

### 诊断

绘制关系簇后找到游离节点，按簇特征判断归属：

### 修复策略

```
游离节点 → 检查内容主题 → 找到最相关的簇
  → 加入簇（补出链到簇内 2 个节点）
  → 确保簇内节点反向链接回该节点（补入链）
  → 验证入链+出链 ≥2
```

### 本次修复的孤点

| 节点 | 原状态 | 加入的簇 | 补的链接 |
|------|--------|---------|---------|
| deepseek-vision-setup | 0出+0入 | tools 簇 | 出: free-ai-model-platforms, llm-router；入: tools-toc, claude-hermes-workflow |
| claude-hermes-workflow | 0出+0入 | guides 簇 | 出: claude-code-config, deepseek-vision-setup；入: home, guides-toc |
| wiki-3d-force-graph | 1出+1入 | knowledge 簇 | 补: knowledge-snapshot |

### 闭环补链（双向链接不足）

| 页面 | 原链数 | 补链 | 使 ≥2 |
|------|:-----:|------|:----:|
| concepts/content/content-pipeline.md | 1 | + ai-friendly-search-apis | 2 |
| tools/content/ai-friendly-search-apis.md | 1 | + content-pipeline-tools | 2 |
| tools/content/content-pipeline-tools.md | 1 | + ai-friendly-search-apis | 2 |
| projects/shuatiwuyou/bugs.md | 1 | + testing-mindset | 2 |

## 收尾验证命令

```bash
# 1. 旧名零残留
for old in deepseek-vision-analysis 3d-wiki claude-code; do
  count=$(grep -rn "\[\[$old\]\]" --include='*.md' ~/knowledge/ | grep -v venv/ | wc -l)
  echo "$old: $count"
done

# 2. Frontmatter 完整性
for f in $(find ~/knowledge -name '*.md' -not -path '*/venv/*' -not -path '*/projects/*'); do
  type=$(grep -m1 '^type:' "$f")
  tags=$(grep -c '^tags:' "$f")
  [ -z "$type" ] && echo "⚠️ 缺type: $f"
  [ "$tags" -eq 0 ] && echo "⚠️ 缺tags: $f"
done

# 3. 链接 ≥2（macOS 用 -E 代替 -P）
for f in $(find ~/knowledge -name '*.md' -not -path '*/venv/*' -not -name '*toc.md' -not -name 'home.md'); do
  links=$(grep -oE '\[\[[^]]+\]\]' "$f" | wc -l)
  [ "$links" -lt 2 ] && echo "⚠️ 链接不足($links): $f"
done
```

## macOS 注意事项

- `grep -P`（Perl 正则）不支持 → 用 `grep -E`
- `sed -i ''`（BSD sed 需要空字符串参数）
- `find -not -path` 语法在 macOS find 中要注意路径写法
