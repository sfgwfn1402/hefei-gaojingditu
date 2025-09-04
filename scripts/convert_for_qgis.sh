#!/bin/bash

# 合肥车路云项目 - QGIS兼容MBTiles生成脚本
# 
# 采用公司标准的数据处理流程，但优化为QGIS兼容：
# 1. 从hd_cdx.json生成chdx_tiles_qgis.mbtiles (车道线瓦片，8-16级QGIS兼容)
# 2. 从hd_cdm.json生成chdm_tiles_qgis.mbtiles (车道面瓦片，8-16级QGIS兼容)  
# 3. 使用tile-join合并两个瓦片文件为hefei_map_qgis.mbtiles
#
# 优势：
# - 保持与公司标准相同的数据处理流程
# - 使用QGIS推荐的缩放级别(8-16级)，确保兼容性
# - 添加完整的QGIS元数据支持
# - 生成QGIS原生支持的MBTiles格式
#
# 前置条件：
# 1. 已安装tippecanoe和tile-join工具
# 2. 已准备hd_cdx.json和hd_cdm.json数据文件
#
# 使用方法：
# ./scripts/convert_for_qgis.sh

echo "🚀 开始QGIS兼容MBTiles生成流程..."

# 获取脚本所在目录和项目根目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# 定义数据文件路径
RAW_DATA_DIR="$PROJECT_ROOT/data/raw"
PROCESSED_DIR="$PROJECT_ROOT/data/processed"
CDX_FILE="$RAW_DATA_DIR/hd_cdx.json"
CDM_FILE="$RAW_DATA_DIR/hd_cdm.json"

# 定义输出文件路径
CHDX_TILES_QGIS="$PROCESSED_DIR/chdx_tiles_qgis.mbtiles"
CHDM_TILES_QGIS="$PROCESSED_DIR/chdm_tiles_qgis.mbtiles"
QGIS_MBTILES="$PROCESSED_DIR/hefei_map_qgis.mbtiles"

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
[ -f "$CHDX_TILES_QGIS" ] && rm "$CHDX_TILES_QGIS"
[ -f "$CHDM_TILES_QGIS" ] && rm "$CHDM_TILES_QGIS"
[ -f "$QGIS_MBTILES" ] && rm "$QGIS_MBTILES"

echo ""
echo "🏗️  步骤1: 生成车道线瓦片 (chdx_tiles_qgis.mbtiles)"
echo "⏳ 缩放级别: 8-16 (QGIS兼容)"
echo "📁 输入文件: hd_cdx.json"

# 生成车道线瓦片 - 采用公司标准流程但调整缩放级别
tippecanoe \
    -o "$CHDX_TILES_QGIS" \
    --force \
    --minimum-zoom=8 \
    --maximum-zoom=16 \
    --base-zoom=13 \
    --name="合肥车路云高精地图-车道线" \
    --attribution="HeFei CheLuYun Project" \
    --description="合肥车路云项目车道线数据，QGIS兼容版本" \
    --drop-densest-as-needed \
    --extend-zooms-if-still-dropping \
    --detect-shared-borders \
    --simplification=10 \
    "$CDX_FILE"

if [ $? -ne 0 ]; then
    echo "❌ 车道线瓦片生成失败"
    exit 1
fi

echo "✅ 车道线瓦片生成成功: $CHDX_TILES_QGIS"
echo "   文件大小: $(du -h "$CHDX_TILES_QGIS" | cut -f1)"

echo ""
echo "🏗️  步骤2: 生成车道面瓦片 (chdm_tiles_qgis.mbtiles)"
echo "⏳ 缩放级别: 8-16 (QGIS兼容)"
echo "📁 输入文件: hd_cdm.json"

# 生成车道面瓦片 - 采用公司标准流程但调整缩放级别
tippecanoe \
    -o "$CHDM_TILES_QGIS" \
    --force \
    --minimum-zoom=8 \
    --maximum-zoom=16 \
    --base-zoom=13 \
    --name="合肥车路云高精地图-车道面" \
    --attribution="HeFei CheLuYun Project" \
    --description="合肥车路云项目车道面数据，QGIS兼容版本" \
    --drop-densest-as-needed \
    --extend-zooms-if-still-dropping \
    --detect-shared-borders \
    --simplification=10 \
    "$CDM_FILE"

if [ $? -ne 0 ]; then
    echo "❌ 车道面瓦片生成失败"
    exit 1
fi

echo "✅ 车道面瓦片生成成功: $CHDM_TILES_QGIS"
echo "   文件大小: $(du -h "$CHDM_TILES_QGIS" | cut -f1)"

echo ""
echo "🔗 步骤3: 合并瓦片文件 (hefei_map_qgis.mbtiles)"
echo "⏳ 合并车道面和车道线瓦片..."

# 合并瓦片 - 与公司标准流程一致
tile-join -o "$QGIS_MBTILES" "$CHDM_TILES_QGIS" "$CHDX_TILES_QGIS"

if [ $? -ne 0 ]; then
    echo "❌ 瓦片合并失败"
    exit 1
fi

echo "✅ 瓦片合并成功: $QGIS_MBTILES"

echo ""
echo "🔧 步骤4: 优化QGIS元数据"
echo "⏳ 添加QGIS所需的元数据..."

# 使用sqlite3添加QGIS需要的额外元数据
sqlite3 "$QGIS_MBTILES" << EOF
-- 确保关键元数据存在
INSERT OR REPLACE INTO metadata (name, value) VALUES ('name', '合肥车路云高精地图');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('type', 'overlay');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('version', '1.0.0');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('description', '合肥车路云项目高精地图数据，包含车道线和车道面信息，QGIS兼容版本');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('format', 'pbf');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('bounds', '117.129643,31.829564,117.145039,31.846806');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('center', '117.135565,31.837115,13');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('minzoom', '8');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('maxzoom', '16');
INSERT OR REPLACE INTO metadata (name, value) VALUES ('attribution', 'HeFei CheLuYun Project');
EOF

echo "✅ 元数据优化完成"

# 生成详细统计信息
echo ""
echo "📊 生成结果统计:"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"

# 检查最终文件
FINAL_SIZE=$(du -h "$QGIS_MBTILES" | cut -f1)
echo "📁 QGIS兼容文件: $QGIS_MBTILES ($FINAL_SIZE)"

# 检查瓦片数量和元数据
if command -v sqlite3 >/dev/null 2>&1; then
    TILE_COUNT=$(sqlite3 "$QGIS_MBTILES" "SELECT COUNT(*) FROM tiles;" 2>/dev/null || echo "未知")
    MIN_ZOOM=$(sqlite3 "$QGIS_MBTILES" "SELECT value FROM metadata WHERE name='minzoom';" 2>/dev/null || echo "8")
    MAX_ZOOM=$(sqlite3 "$QGIS_MBTILES" "SELECT value FROM metadata WHERE name='maxzoom';" 2>/dev/null || echo "16")
    
    echo "🔢 瓦片总数: $TILE_COUNT 个"
    echo "🔍 缩放级别: $MIN_ZOOM - $MAX_ZOOM"
    
    # 检查元数据完整性
    METADATA_COUNT=$(sqlite3 "$QGIS_MBTILES" "SELECT COUNT(*) FROM metadata;" 2>/dev/null || echo "0")
    echo "📋 元数据项数: $METADATA_COUNT 个"
    
    # 检查图层信息
    LAYERS=$(sqlite3 "$QGIS_MBTILES" "SELECT value FROM metadata WHERE name='json';" 2>/dev/null | jq -r '.vector_layers[].id' 2>/dev/null || echo "")
    if [ -n "$LAYERS" ]; then
        echo "📋 包含图层:"
        echo "$LAYERS" | while read layer; do
            [ -n "$layer" ] && echo "   - $layer"
        done
    fi
    
    # 检查表结构
    TABLES=$(sqlite3 "$QGIS_MBTILES" ".tables" 2>/dev/null || echo "")
    echo "📊 数据表: $TABLES"
    
    # 验证关键元数据
    echo ""
    echo "🔍 关键元数据验证:"
    NAME=$(sqlite3 "$QGIS_MBTILES" "SELECT value FROM metadata WHERE name='name';" 2>/dev/null || echo "未设置")
    TYPE=$(sqlite3 "$QGIS_MBTILES" "SELECT value FROM metadata WHERE name='type';" 2>/dev/null || echo "未设置")
    FORMAT=$(sqlite3 "$QGIS_MBTILES" "SELECT value FROM metadata WHERE name='format';" 2>/dev/null || echo "未设置")
    
    echo "   名称: $NAME"
    echo "   类型: $TYPE"
    echo "   格式: $FORMAT"
else
    echo "🔢 瓦片统计: 需要sqlite3工具查看详细信息"
fi

echo ""
echo "🎉 QGIS兼容MBTiles生成完成!"
echo ""
echo "📂 生成的文件:"
echo "   车道线瓦片: $CHDX_TILES_QGIS ($(du -h "$CHDX_TILES_QGIS" | cut -f1))"
echo "   车道面瓦片: $CHDM_TILES_QGIS ($(du -h "$CHDM_TILES_QGIS" | cut -f1))"
echo "   QGIS版本:   $QGIS_MBTILES ($FINAL_SIZE)"
echo ""
echo "🗺️  QGIS使用方法:"
echo "   1. 打开QGIS Desktop"
echo "   2. 图层 → 添加图层 → 添加矢量瓦片图层"
echo "   3. 选择文件: $QGIS_MBTILES"
echo "   4. 或直接拖拽文件到QGIS窗口"
echo ""
echo "🌐 Web服务测试:"
echo "   1. 启动服务: python3 scripts/serve_map.py"
echo "   2. 访问页面: http://localhost:8000/web/map_viewer.html"
echo ""
echo "💡 提示:"
echo "   - 该版本采用与公司标准相同的数据处理流程"
echo "   - 使用8-16级缩放，更适合QGIS显示"
echo "   - 包含完整元数据，确保QGIS兼容性"
echo "   - 保持车道线和车道面数据分离的优势"
echo ""
echo "✨ 处理完成!"