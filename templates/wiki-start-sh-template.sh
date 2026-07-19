#!/bin/bash
# 启动 Wiki Web 服务（带 PID 锁，防止重复启动）
# 使用: ./start.sh

WIKI_DIR="$(cd "$(dirname "$0")" && pwd)"
PID_FILE="$WIKI_DIR/.wiki-server.pid"
PORT=${WIKI_PORT:-8001}

if [ -f "$PID_FILE" ] && kill -0 $(cat "$PID_FILE") 2>/dev/null; then
    echo "Wiki server 已在运行 → http://localhost:$PORT/"
    exit 0
fi

cd "$WIKI_DIR"
# macOS: 优先用系统 Python 路径，避免后台子进程找不到 markdown 模块
PYTHON=$(which python3 2>/dev/null || echo python3)
$PYTHON wiki_server.py &
echo $! > "$PID_FILE"
echo "Wiki server 已启动"
echo "2D: http://localhost:$PORT/  3D: http://localhost:$PORT/3d"
