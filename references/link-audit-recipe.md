# Wikilink 全量审计方案

*通过 HTTP 验证知识库所有 `[[links]]` 是否可达，而非仅做文件存在性检查。*

## 适用场景

- 新增节点后检查是否有断链
- 批量重命名/移动页面后验证零残留
- 用户报告 Wiki 页面 404 时排查

## 审计命令

```bash
# 1. 提取所有唯一链接（排除假阳性模板文本）
cd ~/knowledge
grep -rn '\[\[[^]]\+\]\]' --include='*.md' . 2>/dev/null \
  | grep -v 'venv/' \
  | grep -v '/wiki/' \
  | sed 's/.*\[\[\([^]]*\)\]\].*/\1/' \
  | sort -u \
  | grep -vE '^(文件名|相关链接|页面[12]|双括号|其他节点名|wikilinks)$' \
  > /tmp/wiki-links.txt

echo "共 $(wc -l < /tmp/wiki-links.txt) 唯一链接"

# 2. 逐条 HTTP 验证
> /tmp/wiki-broken.txt
while IFS= read -r link; do
  code=$(curl -s -o /dev/null -w "%{http_code}" --max-time 2 \
    "http://localhost:8002/${link%%#*}" 2>/dev/null)
  if [ "$code" != "200" ]; then
    echo "❌ HTTP $code  [[$link]]" | tee -a /tmp/wiki-broken.txt
  else
    echo "✅ $link"
  fi
done < /tmp/wiki-links.txt

echo ""
echo "=== 断链汇总 ==="
cat /tmp/wiki-broken.txt
```

## Wiki 服务器链接解析规则

| 规则 | 说明 | 示例 |
|------|------|------|
| **短名解析** | `[[name]]` → 查找所有 `.md` 文件最后一节文件名 | `[[bugs]]` → `projects/shuatiwuyou/bugs.md` |
| **完整路径** | `[[path/to/page]]` → 直接查找 `/path/to/page.md` | `[[projects/ai-ticket-platform/wiki/concepts/architecture]]` → 存在 ✅ |
| **锚点链接** | `[[page#section]]` → 导航到 page 再跳转锚点 | `[[concepts-toc#llm-原理-llm]]` → 取 `#` 前部分 `concepts-toc` 验证 |
| **显示文本** | `[[target\|显示文本]]` → 链接到 target，显示"显示文本" | 验证 target 部分即可 |

## 常见断链原因及修复

| 断链模式 | 原因 | 修复 |
|---------|------|------|
| `[[parent/child]]` | Wiki 服务器用短名（`split('/')[-1]`）而非完整路径 | 改为纯短名 `[[child]]` |
| `[[project-name]]` 404 | 入口页文件是 `index.md` 而非 `<project>.md` | 重命名 `index.md` → `<project>.md` |
| `[[wiki/concepts/xxx]]` | 外部子 Wiki 链接缺 `projects/<name>/` 前缀 | 补全为 `[[projects/<name>/wiki/concepts/xxx]]` |
| `[[page]]` 指向不存在的页面 | 创建页面时用了错误文件名，或页面已被删除 | 创建对应页面或移除链接 |

## 实际案例（2026-07-19）

在一次 53 条链接的全量审计中，发现并修复了 14 处断链：

1. **7 处 `[[parent/child]]` 模式** — `home.md`、`shuatiwuyou.md`、`uhh-mall/*.md` 中用 `[[shuatiwuyou/bugs]]` 等，改为 `[[bugs]]`、`[[deployment]]`、`[[jar-hotpatch]]`
2. **1 处文件命名错误** — `projects/blog/index.md` → `projects/blog/blog.md`，因短名是 `index` 而非 `blog`
3. **5 处外部 Wiki 路径缺前缀** — `ai-ticket-platform.md` 中 `[[wiki/concepts/architecture]]` 缺 `projects/ai-ticket-platform/` 前缀
4. **1 处新建页面链接到不存在的工具页** — `blog.md` 中 `[[nextjs-app]]`、`[[docker-deploy]]`、`[[tailwindcss-v4]]` 改为 `[[docker]]`、`[[cloudflare-tunnel]]`

全量审计耗时约 2 分钟（53 次 curl 调用，平均 2s 超时）。
