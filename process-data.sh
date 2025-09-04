#!/bin/bash

# 合肥高精地图数据处理脚本

echo "========================================"
echo "      合肥高精地图数据处理"
echo "========================================"

# 获取脚本所在目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"

echo "步骤1: 处理原始JSON数据..."

# 检查原始数据文件
if [ ! -f "data/raw/hd_cdx.json" ] || [ ! -f "data/raw/hd_cdm.json" ]; then
    echo "错误: 找不到原始数据文件"
    echo "请确保以下文件存在:"
    echo "  - data/raw/hd_cdx.json"
    echo "  - data/raw/hd_cdm.json"
    exit 1
fi

# 运行Python数据处理脚本
echo "合并JSON文件..."
python3 scripts/merge_json_to_geojson.py

if [ $? -ne 0 ]; then
    echo "数据处理失败"
    exit 1
fi

echo ""
echo "步骤2: 生成瓦片文件..."

# 运行瓦片生成脚本
chmod +x scripts/convert_to_mbtiles.sh
./scripts/convert_to_mbtiles.sh

if [ $? -ne 0 ]; then
    echo "瓦片生成失败"
    exit 1
fi

echo ""
echo "========================================"
echo "数据处理完成！"
echo "生成的文件："
echo "  - data/processed/hefei_map.geojson"
echo "  - data/processed/hefei_map.mbtiles"
echo ""
echo "现在可以运行服务器："
echo "  ./start.sh"
echo "========================================"