#!/bin/bash

# 合肥高精地图可视化系统启动脚本

echo "========================================"
echo "      合肥高精地图可视化系统"
echo "========================================"

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

# 检查Python是否可用
if ! command -v python3 >/dev/null 2>&1; then
    echo "错误: 未找到Python3，请先安装Python3"
    exit 1
fi

echo "检查项目文件..."

# 检查必要的目录和文件
required_dirs=("data/raw" "data/processed" "scripts" "web")
for dir in "${required_dirs[@]}"; do
    if [ ! -d "$dir" ]; then
        echo "警告: 目录 $dir 不存在"
    fi
done

# 检查数据文件
if [ ! -f "data/processed/hefei_map.mbtiles" ]; then
    echo "错误: 找不到瓦片文件 data/processed/hefei_map.mbtiles"
    echo "请先运行数据处理脚本: npm run process-data"
    exit 1
fi

if [ ! -f "web/view_map.html" ]; then
    echo "错误: 找不到网页文件 web/view_map.html"
    exit 1
fi

echo "启动HTTP服务器..."
echo "访问地址: http://localhost:8000/web/view_map.html"
echo "按 Ctrl+C 停止服务器"
echo ""

# 启动服务器
python3 scripts/serve_map.py