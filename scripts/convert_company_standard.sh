#!/bin/bash

# 合肥车路云项目 - 公司标准MBTiles生成脚本
# 
# 采用公司标准的数据处理流程：
# 1. 从hd_cdx.json生成chdx_tiles.mbtiles (车道线瓦片，15-23级高精度)
# 2. 从hd_cdm.json生成chdm_tiles.mbtiles (车道面瓦片，15-23级高精度)  
# 3. 使用tile-join合并两个瓦片文件为hefi_map.mbtiles
#
# 优势：
# - 保持车道线和车道面数据分离，便于图层控制
# - 使用高精度缩放级别(15-23级)，适合详细展示
# - 与公司生产环境保持一致
#
# 前置条件：
# 1. 已安装tippecanoe和tile-join工具
# 2. 已准备hd_cdx.json和hd_cdm.json数据文件
#
# 使用方法：
# ./scripts/convert_company_standard.sh

echo "🚀 开始公司标准MBTiles生成流程..."

# 获取脚本所在目录和项目根目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# 定义数据文件路径
RAW_DATA_DIR="$PROJECT_ROOT/data/raw"
PROCESSED_DIR="$PROJECT_ROOT/data/processed"
CDX_FILE="$RAW_DATA_DIR/hd_cdx.json"
CDM_FILE="$RAW_DATA_DIR/hd_cdm.json"

# 定义输出文件路径
CHDX_TILES="$PROCESSED_DIR/chdx_tiles.mbtiles"
CHDM_TILES="$PROCESSED_DIR/chdm_tiles.mbtiles"
FINAL_TILES="$PROCESSED_DIR/hefi_map.mbtiles"

# 创建输出目录
mkdir -p "$PROCESSED_DIR"

echo "📂 检查数据文件..."

# 检查hd_cdx.json文件
if [ ! -f "$CDX_FILE" ]; then
    echo "❌ 未找到车道线数据文件: $CDX_FILE"
    echo "📋 请确保以下文件存在:"
    echo "   $CDX_FILE"
    echo "   $CDM_FILE"
    exit 1
fi

# 检查hd_cdm.json文件
if [ ! -f "$CDM_FILE" ]; then
    echo "❌ 未找到车道面数据文件: $CDM_FILE"
    echo "📋 请确保以下文件存在:"
    echo "   $CDX_FILE"
    echo "   $CDM_FILE"
    exit 1
fi

echo "✅ 数据文件检查通过"
echo "   车道线文件: $CDX_FILE ($(du -h "$CDX_FILE" | cut -f1))"
echo "   车道面文件: $CDM_FILE ($(du -h "$CDM_FILE" | cut -f1))"

# 检查tippecanoe工具
echo "🔧 检查tippecanoe工具..."
if ! command -v tippecanoe >/dev/null 2>&1; then
    echo "❌ 未找到tippecanoe工具"
    echo "📋 请安装tippecanoe:"
    echo "   macOS: brew install tippecanoe"
    echo "   Ubuntu/Debian: sudo apt-get install tippecanoe"
    exit 1
fi

# 检查tile-join工具
echo "🔧 检查tile-join工具..."
if ! command -v tile-join >/dev/null 2>&1; then
    echo "❌ 未找到tile-join工具"
    echo "📋 tile-join通常随tippecanoe一起安装"
    echo "   如果tippecanoe已安装但找不到tile-join，请重新安装tippecanoe"
    exit 1
fi

echo "✅ 工具检查通过"

# 删除旧的输出文件
echo "🗑️  清理旧文件..."
[ -f "$CHDX_TILES" ] && rm "$CHDX_TILES"
[ -f "$CHDM_TILES" ] && rm "$CHDM_TILES"
[ -f "$FINAL_TILES" ] && rm "$FINAL_TILES"

echo ""
echo "🏗️  步骤1: 生成车道线瓦片 (chdx_tiles.mbtiles)"
echo "⏳ 缩放级别: 15-23 (高精度)"
echo "📁 输入文件: hd_cdx.json"

# 生成车道线瓦片 - 与公司命令完全一致
tippecanoe -o "$CHDX_TILES" -Z 15 -z 23 "$CDX_FILE"

if [ $? -ne 0 ]; then
    echo "❌ 车道线瓦片生成失败"
    exit 1
fi

echo "✅ 车道线瓦片生成成功: $CHDX_TILES"
echo "   文件大小: $(du -h "$CHDX_TILES" | cut -f1)"

echo ""
echo "🏗️  步骤2: 生成车道面瓦片 (chdm_tiles.mbtiles)"
echo "⏳ 缩放级别: 15-23 (高精度)"
echo "📁 输入文件: hd_cdm.json"

# 生成车道面瓦片 - 与公司命令完全一致
tippecanoe -o "$CHDM_TILES" -Z 15 -z 23 "$CDM_FILE"

if [ $? -ne 0 ]; then
    echo "❌ 车道面瓦片生成失败"
    exit 1
fi

echo "✅ 车道面瓦片生成成功: $CHDM_TILES"
echo "   文件大小: $(du -h "$CHDM_TILES" | cut -f1)"

echo ""
echo "🔗 步骤3: 合并瓦片文件 (hefi_map.mbtiles)"
echo "⏳ 合并车道面和车道线瓦片..."

# 合并瓦片 - 与公司命令完全一致
tile-join -o "$FINAL_TILES" "$CHDM_TILES" "$CHDX_TILES"

if [ $? -ne 0 ]; then
    echo "❌ 瓦片合并失败"
    exit 1
fi

echo "✅ 瓦片合并成功: $FINAL_TILES"

# 生成详细统计信息
echo ""
echo "📊 生成结果统计:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 检查最终文件
FINAL_SIZE=$(du -h "$FINAL_TILES" | cut -f1)
echo "📁 最终文件: $FINAL_TILES ($FINAL_SIZE)"

# 检查瓦片数量
if command -v sqlite3 >/dev/null 2>&1; then
    TILE_COUNT=$(sqlite3 "$FINAL_TILES" "SELECT COUNT(*) FROM tiles;" 2>/dev/null || echo "未知")
    MIN_ZOOM=$(sqlite3 "$FINAL_TILES" "SELECT MIN(zoom_level) FROM tiles;" 2>/dev/null || echo "15")
    MAX_ZOOM=$(sqlite3 "$FINAL_TILES" "SELECT MAX(zoom_level) FROM tiles;" 2>/dev/null || echo "23")
    
    echo "🔢 瓦片总数: $TILE_COUNT 个"
    echo "🔍 缩放级别: $MIN_ZOOM - $MAX_ZOOM"
    
    # 检查图层信息
    LAYERS=$(sqlite3 "$FINAL_TILES" "SELECT value FROM metadata WHERE name='json';" 2>/dev/null | jq -r '.layers[].id' 2>/dev/null || echo "")
    if [ -n "$LAYERS" ]; then
        echo "📋 包含图层:"
        echo "$LAYERS" | while read layer; do
            echo "   - $layer"
        done
    fi
else
    echo "🔢 瓦片统计: 需要sqlite3工具查看详细信息"
fi

echo ""
echo "🎉 公司标准MBTiles生成完成!"
echo ""
echo "📂 生成的文件:"
echo "   车道线瓦片: $CHDX_TILES ($(du -h "$CHDX_TILES" | cut -f1))"
echo "   车道面瓦片: $CHDM_TILES ($(du -h "$CHDM_TILES" | cut -f1))"
echo "   合并瓦片:   $FINAL_TILES ($FINAL_SIZE)"
echo ""
echo "🌐 使用方法:"
echo "   1. 启动服务: python3 scripts/serve_map.py"
echo "   2. 访问页面: http://localhost:8000/map_viewer.html"
echo "   3. QGIS查看: 直接拖拽 $FINAL_TILES 到QGIS"
echo ""
echo "✨ 与公司环境保持一致，可以正常展示!"