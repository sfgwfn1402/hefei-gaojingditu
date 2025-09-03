#!/bin/bash

# 合肥车路云项目 - MBTiles矢量瓦片生成脚本
# 使用Tippecanoe工具将合并后的GeoJSON转换为标准MBTiles格式
# 
# 数据处理流程：
# JSON源数据 -> merge_json_to_geojson.py(数据合并) -> convert_to_mbtiles.sh(瓦片生成) -> 前端展示
#
# 功能说明：
# - 专注于tippecanoe矢量瓦片生成
# - 生成QGIS兼容的MBTiles文件
# - 包含完整的元数据信息
# - 支持8-16级缩放层级
#
# 前置条件：
# 1. 已安装tippecanoe工具
# 2. 已运行merge_json_to_geojson.py生成合并的GeoJSON文件
#
# 使用方法：
# ./scripts/convert_to_mbtiles.sh

echo "🚀 开始生成MBTiles矢量瓦片..."

# 获取脚本所在目录和项目根目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# 定义输入和输出文件路径
MERGED_FILE="$PROJECT_ROOT/data/processed/hefei_map.geojson"
OUTPUT_MBTILES="$PROJECT_ROOT/data/processed/hefei_map.mbtiles"

# 检查是否存在预处理的GeoJSON文件
echo "检查预处理的GeoJSON文件..."
if [ ! -f "$MERGED_FILE" ]; then
    echo "❌ 未找到合并后的GeoJSON文件: $MERGED_FILE"
    echo "📋 请先运行数据合并步骤:"
    echo "   cd $PROJECT_ROOT && python3 scripts/merge_json_to_geojson.py"
    echo ""
    echo "💡 完整的数据处理流程:"
    echo "   1. python3 scripts/merge_json_to_geojson.py   # 合并JSON数据"
    echo "   2. ./scripts/convert_to_mbtiles.sh          # 生成MBTiles瓦片"
    echo "   3. python3 scripts/serve_map.py            # 启动地图服务"
    exit 1
fi

echo "✅ 找到合并后的GeoJSON文件: $MERGED_FILE"
echo "📊 GeoJSON包含 $(jq '.features | length' "$MERGED_FILE" 2>/dev/null || echo "未知数量") 个要素"

# 检查tippecanoe工具
echo "检查tippecanoe工具..."
if ! command -v tippecanoe >/dev/null 2>&1; then
    echo "❌ 未找到tippecanoe工具"
    echo "📋 请安装tippecanoe:"
    echo "   macOS: brew install tippecanoe"
    echo "   Ubuntu/Debian: sudo apt-get install tippecanoe"
    echo "   CentOS/RHEL: 需要从源码编译安装"
    echo ""
    echo "💡 tippecanoe是生成高质量矢量瓦片的专业工具"
    exit 1
fi

echo "✅ tippecanoe工具已就绪"

# 删除旧的MBTiles文件（如果存在）
if [ -f "$OUTPUT_MBTILES" ]; then
    echo "🗑️  删除现有的MBTiles文件..."
    rm "$OUTPUT_MBTILES"
fi

# 使用tippecanoe生成MBTiles文件
echo "🔧 使用tippecanoe生成矢量瓦片..."
echo "⏳ 这可能需要一些时间，请稍候..."
# tippecanoe转换配置
tippecanoe \
    -o "$OUTPUT_MBTILES" \
    --force \
    --minimum-zoom=8 \
    --maximum-zoom=16 \
    --base-zoom=13 \
    --layer=hefei_map \
    --name="合肥车路云高精地图" \
    --attribution="HeFei CheLuYun Project" \
    --description="合肥车路云项目高精地图数据，包含车道线和车道面信息" \
    --drop-densest-as-needed \
    --extend-zooms-if-still-dropping \
    --detect-shared-borders \
    --simplification=10 \
    "$MERGED_FILE"
    
# 检查tippecanoe执行结果
if [ $? -eq 0 ]; then
    echo "✅ MBTiles文件生成成功: $OUTPUT_MBTILES"
    
    # 验证生成的文件
    echo "📊 验证生成的MBTiles文件..."
    
    # 检查文件大小
    FILE_SIZE=$(du -h "$OUTPUT_MBTILES" | cut -f1)
    echo "   文件大小: $FILE_SIZE"
    
    # 检查瓦片数量
    TILE_COUNT=$(sqlite3 "$OUTPUT_MBTILES" "SELECT COUNT(*) FROM tiles;" 2>/dev/null || echo "未知")
    echo "   瓦片数量: $TILE_COUNT 个"
    
    # 检查缩放级别范围
    MIN_ZOOM=$(sqlite3 "$OUTPUT_MBTILES" "SELECT MIN(zoom_level) FROM tiles;" 2>/dev/null || echo "8")
    MAX_ZOOM=$(sqlite3 "$OUTPUT_MBTILES" "SELECT MAX(zoom_level) FROM tiles;" 2>/dev/null || echo "16")
    echo "   缩放级别: $MIN_ZOOM - $MAX_ZOOM"
    
    # 检查表结构
    TABLES=$(sqlite3 "$OUTPUT_MBTILES" ".tables" 2>/dev/null || echo "")
    echo "   数据表: $TABLES"
    
else
    echo "❌ tippecanoe执行失败"
    echo "💡 可能的原因:"
    echo "   - GeoJSON文件格式有误"
    echo "   - tippecanoe版本过旧"
    echo "   - 磁盘空间不足"
    exit 1
fi

# 显示最终结果
echo ""
echo "🎉 MBTiles矢量瓦片生成完成!"
echo ""
echo "📂 生成的文件:"
echo "   输入文件: $MERGED_FILE"
echo "   输出文件: $OUTPUT_MBTILES ($FILE_SIZE)"
echo ""
echo "🗺️  QGIS使用方法:"
echo "   1. 打开QGIS Desktop"
echo "   2. 直接拖拽MBTiles文件到QGIS窗口"
echo "   3. 或通过 图层 → 添加图层 → 添加矢量图层"
echo ""
echo "🌐 Web服务测试:"
echo "   方法1: npx tileserver-gl \"$OUTPUT_MBTILES\""
echo "   方法2: python3 scripts/serve_map.py"
echo "   然后访问: http://localhost:8080"
echo ""
echo "📖 详细使用指南请参考: docs/QGIS_GUIDE.md"
echo ""
echo "✨ 处理完成!"