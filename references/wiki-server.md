# 3D Wiki 服务器快速参考

*LLM Wiki 自带 wiki_server.py 的标准配置和启动流程。*

## 依赖

```bash
pip3 install markdown
```

> **注意**：`pip3 install` 在当前 shell 生效后，`terminal(background=true)` 启动的后台子进程可能找不到模块（`ModuleNotFoundError`）。先在前台验证 `python3 -c "import markdown"` 成功，再用完整路径启动后台服务：
> ```bash
> /Library/Developer/CommandLineTools/usr/bin/python3 wiki_server.py &
> ```
> macOS 上可用 `which python3` 确认当前可用的路径。

## 标准文件结构

```
project/
├── wiki/               ← LLM Wiki 内容（concepts/, entities/, decisions/, raw/）
├── wiki_server.py      ← 3D 可视化服务器（722 行 Python，标准库为主）
└── wiki-3d-lib.js      ← 3d-force-graph v1.80.0（https://github.com/vasturiano/3d-force-graph）
                          Three.js 封装，1.3MB，本地化不走 CDN
```

## 技术栈

| 层 | 语言/工具 | 说明 |
|---|---|---|
| 后端 | Python 3 (stdlib) | http.server + markdown → HTML |
| 3D 前端 | JavaScript | **3d-force-graph** (vasturiano, 5k+ Stars) + Three.js |
| 数据 | Markdown | YAML frontmatter + [[wikilinks]] |

## 启动

```bash
cd project/
python3 wiki_server.py &
```

## 端点

| URL | 内容 |
|-----|------|
| http://localhost:8001/ | 2D 节点索引列表 |
| http://localhost:8001/3d | 3D 力导向图 |
| http://localhost:8001/api/graph | JSON 图数据（节点+边） |

## 关键配置

wiki_server.py 第 21 行：
```python
WIKI_ROOT = Path(__file__).parent / 'wiki'
PORT = 8001
```

- `WIKI_ROOT` 必须指向 wiki/ 目录——和 wiki_server.py 放在同一级
- `PORT` 可改，但 README 里写的是 8001，改了需要同步更新文档

## macOS 注意事项

- 用 `/usr/bin/python3` 完整路径启动，避免 venv/路径问题导致找不到 markdown 模块
- 后台运行：`python3 wiki_server.py &` 或 Hermes 的 `terminal(background=true)`
- 多个项目 Wiki 同时运行时端口不能冲突，建议分配：8001 给第一个项目，8002 给知识库根目录

## 适配根知识库（非项目子目录）

修改 wiki_server.py 三个地方：

```python
# 1. WIKI_ROOT 指向当前目录（不是 ./wiki/）
WIKI_ROOT = Path(__file__).parent
PORT = 8002

# 2. 添加根级目录的类型颜色
TYPE_COLORS = {
    'concept': '#10B981', 'tool': '#3B82F6',
    'project': '#8B5CF6', 'comparison': '#EC4899',
    ...
}

# 3. 因为根级 Wiki 的页面不都有 "## 关系" 章节，
# 需要在 build_graph_data() 里加回退逻辑——从正文提取 [[wikilinks]]：
# 见下方代码块
```

回退提取逻辑（加在 `build_graph_data()` 的 `## 关系` 解析之后）：

```python
seen = set()
for m in re.finditer(r'\[\[([^\]]+)\]\]', body):
    t = m.group(1)
    if t not in seen and not t.startswith('wiki/'):
        seen.add(t)
        links.append({
            'source': slug, 'target': t, 'type': 'references',
        })
```
