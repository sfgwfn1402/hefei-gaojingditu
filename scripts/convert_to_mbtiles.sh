#!/bin/bash

# 合肥车路云项目 - 将GeoJSON文件转换为MBTiles格式
# 使用Tippecanoe工具进行专业的矢量瓦片生成

echo "开始处理合肥车路云地图数据..."

# 获取脚本所在目录和项目根目录
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# 定义输入目录和输出文件
INPUT_DIR="$PROJECT_ROOT/data/raw"
TEMP_DIR="$PROJECT_ROOT/temp"
MERGED_FILE="$PROJECT_ROOT/data/processed/hefei_map.geojson"
OUTPUT_MBTILES="$PROJECT_ROOT/data/processed/hefei_map.mbtiles"

# 创建临时目录
mkdir -p "$TEMP_DIR"

# 复制JSON文件到临时目录并重命名为geojson格式
echo "准备GeoJSON文件..."
cp "$INPUT_DIR/车道线.json" "$TEMP_DIR/车道线.geojson"
cp "$INPUT_DIR/车道面.json" "$TEMP_DIR/车道面.geojson"

# 合并GeoJSON文件
echo "合并GeoJSON文件..."
# 使用jq工具合并文件（如果已安装）
if command -v jq >/dev/null 2>&1; then
    # 创建一个合并的FeatureCollection
    echo '{"type":"FeatureCollection","features":[]}' > "$MERGED_FILE"
    
    # 合并所有要素
    jq -s '{type: "FeatureCollection", features: map(.features[]) | flatten}' "$TEMP_DIR"/*.geojson > "$MERGED_FILE"
else
    # 如果没有jq，使用之前生成的文件
    if [ -f "$PROJECT_ROOT/data/processed/merged_output.geojson" ]; then
        cp "$PROJECT_ROOT/data/processed/merged_output.geojson" "$MERGED_FILE"
    else
        echo "错误: 找不到合并后的GeoJSON文件"
        exit 1
    fi
fi

echo "生成的GeoJSON包含 $(jq '.features | length' "$MERGED_FILE") 个要素"

# 检查是否安装了tippecanoe
if ! command -v tippecanoe >/dev/null 2>&1; then
    echo "警告: 未找到tippecanoe工具"
    echo "请安装tippecanoe以获得最佳转换效果:"
    echo "  macOS: brew install tippecanoe"
    echo "  Ubuntu/Debian: sudo apt-get install tippecanoe"
    
    echo "使用系统已有的MBTiles文件..."
    if [ -f "$PROJECT_ROOT/data/processed/merged_output.mbtiles" ]; then
        cp "$PROJECT_ROOT/data/processed/merged_output.mbtiles" "$OUTPUT_MBTILES"
        echo "已复制现有MBTiles文件到 $OUTPUT_MBTILES"
    else
        echo "错误: 找不到MBTiles文件且未安装tippecanoe"
        exit 1
    fi
else
    # 使用tippecanoe转换GeoJSON为MBTiles
    echo "使用tippecanoe生成MBTiles文件..."
    echo "这可能需要一些时间，请稍候..."
    
    tippecanoe \
        -o "$OUTPUT_MBTILES" \
        --force \
        -zg \
        --drop-densest-as-needed \
        --extend-zooms-if-still-dropping \
        "$MERGED_FILE"
    
    if [ $? -eq 0 ]; then
        echo "MBTiles文件已成功生成: $OUTPUT_MBTILES"
        
        # 检查并转换为标准表结构
        echo "检查MBTiles表结构..."
        TABLES=$(sqlite3 "$OUTPUT_MBTILES" ".tables")
        
        if echo "$TABLES" | grep -q "images.*map"; then
            echo "检测到复杂表结构（map + images），转换为标准单表结构..."
            
            # 创建备份
            cp "$OUTPUT_MBTILES" "${OUTPUT_MBTILES}.backup"
            
            # 创建标准结构的MBTiles
            TEMP_MBTILES="${OUTPUT_MBTILES}.temp"
            
            # 从复杂结构导出数据到标准结构
            sqlite3 "$OUTPUT_MBTILES" << EOF
.mode csv
.output "${TEMP_DIR}/tiles_data.csv"
SELECT map.zoom_level, map.tile_column, map.tile_row, 
       hex(images.tile_data) as tile_data_hex
FROM map JOIN images ON images.tile_id = map.tile_id 
               AND images.zoom_level = map.zoom_level;
.quit
EOF

            # 创建新的标准结构数据库
            sqlite3 "$TEMP_MBTILES" << EOF
-- 创建metadata表
CREATE TABLE metadata (name TEXT, value TEXT);

-- 创建标准tiles表
CREATE TABLE tiles (
    zoom_level INTEGER,
    tile_column INTEGER,
    tile_row INTEGER,
    tile_data BLOB
);

-- 创建索引
CREATE UNIQUE INDEX tile_index ON tiles (zoom_level, tile_column, tile_row);

-- 复制metadata
INSERT INTO metadata SELECT name, value FROM 
(SELECT name, value FROM "$OUTPUT_MBTILES".metadata);
.quit
EOF

            # 导入瓦片数据
            python3 << EOF
import sqlite3
import csv
import binascii

conn = sqlite3.connect('$TEMP_MBTILES')
cursor = conn.cursor()

with open('${TEMP_DIR}/tiles_data.csv', 'r') as f:
    reader = csv.reader(f)
    for row in reader:
        if len(row) == 4:
            zoom_level, tile_column, tile_row, tile_data_hex = row
            tile_data = binascii.unhexlify(tile_data_hex)
            cursor.execute("""
                INSERT INTO tiles (zoom_level, tile_column, tile_row, tile_data)
                VALUES (?, ?, ?, ?)
            """, (int(zoom_level), int(tile_column), int(tile_row), tile_data))

conn.commit()
conn.close()
print("标准表结构转换完成")
EOF

            # 替换原文件
            mv "$TEMP_MBTILES" "$OUTPUT_MBTILES"
            echo "已转换为标准单表结构"
        else
            echo "已是标准表结构，无需转换"
        fi
    else
        echo "生成MBTiles文件时出错"
        exit 1
    fi
fi

# 清理临时文件
echo "清理临时文件..."
rm -rf "$TEMP_DIR"

# 显示生成的文件信息
if [ -f "$OUTPUT_MBTILES" ]; then
    echo "最终结果:"
    echo "  GeoJSON文件: $MERGED_FILE (用于检查数据)"
    echo "  MBTiles文件: $OUTPUT_MBTILES ($(du -h "$OUTPUT_MBTILES" | cut -f1))"
    echo ""
    echo "您可以使用以下工具查看MBTiles文件:"
    echo "1. tileserver-gl:"
    echo "   npx tileserver-gl $OUTPUT_MBTILES"
    echo "2. 然后在浏览器中访问 http://localhost:8080"
    echo ""
    echo "处理完成!"
else
    echo "错误: MBTiles文件未生成"
    exit 1
fi