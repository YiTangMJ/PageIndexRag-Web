#!/bin/bash

# 切换到脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR" || exit 1

echo ""
echo "========================================"
echo "  PageIndex Web - Starting..."
echo "========================================"
echo ""

# 用于存储后台进程 PID
PIDS=()

# 捕获退出信号 (Ctrl+C 或脚本正常结束)，确保清理子进程
cleanup() {
    echo ""
    echo "Stopping servers..."
    for pid in "${PIDS[@]}"; do
        if kill -0 "$pid" 2>/dev/null; then
            kill "$pid" 2>/dev/null
        fi
    done
    wait 2>/dev/null
    echo "All servers stopped."
    exit 0
}
trap cleanup EXIT INT TERM

echo "[1/2] Starting backend on http://localhost:8001 ..."
# 在后台启动 uvicorn，并将输出重定向到日志（可选，这里直接输出到终端）
python -m uvicorn server.main:app --reload --host 0.0.0.0 --port 8001 & PIDS+=($!)

echo "[2/2] Starting frontend on http://localhost:3000 ..."
# 进入 web 目录并在后台启动 vite
(cd web && npx vite --port 3000 --host) & PIDS+=($!)

echo ""
echo "========================================"
echo "  Backend:  http://localhost:8001/api"
echo "  Frontend: http://localhost:3000"
echo "========================================"
echo ""
echo "Open http://localhost:3000 in your browser."
echo "Press Ctrl+C to stop both servers..."
echo ""

# 保持脚本运行，等待任意一个子进程退出或用户中断
wait
