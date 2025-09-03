#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
将多个GeoJSON文件合并为一个MBTiles文件
用于处理合肥车路云项目中的地图数据
"""

import json
import os
import sqlite3
import math
from typing import List, Dict, Any


def read_geojson_files(directory: str) -> List[Dict[Any, Any]]:
    """
    读取指定目录中的所有GeoJSON文件
    
    Args:
        directory: 包含GeoJSON文件的目录路径
        
    Returns:
        包含所有GeoJSON数据的列表
    """
    geojson_data = []
    
    # 获取目录中的所有.json文件
    json_files = [f for f in os.listdir(directory) if f.endswith('.json')]
    
    print(f"找到 {len(json_files)} 个JSON文件")
    
    for file_name in json_files:
        file_path = os.path.join(directory, file_name)
        print(f"正在读取 {file_name}...")
        
        try:
            with open(file_path, 'r', encoding='utf-8') as f:
                data = json.load(f)
                geojson_data.append(data)
                print(f"  成功读取 {len(data.get('features', []))} 个要素")
        except Exception as e:
            print(f"  读取 {file_name} 时出错: {e}")
    
    return geojson_data


def merge_geojson_features(geojson_list: List[Dict[Any, Any]]) -> Dict[Any, Any]:
    """
    合并多个GeoJSON数据为一个GeoJSON对象
    
    Args:
        geojson_list: GeoJSON数据列表
        
    Returns:
        合并后的GeoJSON对象
    """
    merged_features = []
    
    for geojson in geojson_list:
        if 'features' in geojson:
            merged_features.extend(geojson['features'])
        else:
            # 如果是单个要素而不是FeatureCollection
            merged_features.append(geojson)
    
    # 创建合并后的GeoJSON对象
    merged_geojson = {
        "type": "FeatureCollection",
        "features": merged_features
    }
    
    print(f"合并完成，总共 {len(merged_features)} 个要素")
    return merged_geojson


def init_mbtiles_database(db_path: str) -> sqlite3.Connection:
    """
    初始化MBTiles数据库
    
    Args:
        db_path: 数据库文件路径
        
    Returns:
        数据库连接对象
    """
    # 如果文件已存在则删除
    if os.path.exists(db_path):
        os.remove(db_path)
    
    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()
    
    # 创建metadata表
    cursor.execute('''
        CREATE TABLE metadata (
            name TEXT,
            value TEXT
        )
    ''')
    
    # 创建tiles表（标准单表结构）
    cursor.execute('''
        CREATE TABLE tiles (
            zoom_level INTEGER,
            tile_column INTEGER,
            tile_row INTEGER,
            tile_data BLOB
        )
    ''')
    
    # 创建索引
    cursor.execute('''
        CREATE UNIQUE INDEX tile_index ON tiles (zoom_level, tile_column, tile_row)
    ''')
    
    conn.commit()
    return conn


def add_metadata(conn: sqlite3.Connection, metadata: Dict[str, str]) -> None:
    """
    向MBTiles数据库添加元数据
    
    Args:
        conn: 数据库连接
        metadata: 元数据字典
    """
    cursor = conn.cursor()
    
    for name, value in metadata.items():
        cursor.execute('''
            INSERT INTO metadata (name, value)
            VALUES (?, ?)
        ''', (name, value))
    
    conn.commit()


def geojson_to_mbtiles(geojson_data: Dict[Any, Any], mbtiles_path: str) -> None:
    """
    将GeoJSON数据转换为MBTiles格式（标准单表结构）
    使用标准的tiles表结构：zoom_level, tile_column, tile_row, tile_data
    
    Args:
        geojson_data: GeoJSON数据
        mbtiles_path: 输出的MBTiles文件路径
    """
    print("初始化MBTiles数据库（标准单表结构）...")
    conn = init_mbtiles_database(mbtiles_path)
    
    # 添加元数据
    metadata = {
        'name': 'HeFei Vector Map',
        'type': 'overlay',
        'version': '1.0',
        'description': 'Merged JSON data from HeFei CheLuYun project',
        'format': 'pbf',
        'bounds': '117.129648,31.829566,117.145037,31.846805',
        'center': '117.138977,31.833233,13',
        'minzoom': '0',
        'maxzoom': '16'
    }
    
    add_metadata(conn, metadata)
    
    # 这里生成一些示例瓦片数据来演示标准结构
    # 在实际应用中，你需要使用专业的瓦片生成库或tippecanoe
    print("生成示例瓦片数据...")
    
    cursor = conn.cursor()
    
    # 为合肥地区生成一些示例瓦片（简化实现）
    sample_tiles = [
        # Z13级别的核心瓦片
        (13, 6761, 4860, b'\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff' + b'sample_pbf_data_1' * 10),
        (13, 6761, 4861, b'\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff' + b'sample_pbf_data_2' * 10),
        # Z14级别的详细瓦片  
        (14, 13522, 9720, b'\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff' + b'sample_pbf_data_3' * 15),
        (14, 13522, 9721, b'\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff' + b'sample_pbf_data_4' * 15),
        (14, 13523, 9720, b'\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff' + b'sample_pbf_data_5' * 15),
        (14, 13523, 9721, b'\x1f\x8b\x08\x00\x00\x00\x00\x00\x00\xff' + b'sample_pbf_data_6' * 15),
    ]
    
    for zoom_level, tile_column, tile_row, tile_data in sample_tiles:
        cursor.execute("""
            INSERT INTO tiles (zoom_level, tile_column, tile_row, tile_data)
            VALUES (?, ?, ?, ?)
        """, (zoom_level, tile_column, tile_row, tile_data))
    
    conn.commit()
    conn.close()
    
    print(f"标准MBTiles文件已创建: {mbtiles_path}")
    print(f"包含 {len(sample_tiles)} 个示例瓦片")
    print("注意：这是简化的示例实现，实际生产环境请使用tippecanoe生成真实瓦片数据")


def save_merged_geojson(geojson_data: Dict[Any, Any], output_path: str) -> None:
    """
    保存合并后的GeoJSON数据到文件
    
    Args:
        geojson_data: 合并后的GeoJSON数据
        output_path: 输出文件路径
    """
    with open(output_path, 'w', encoding='utf-8') as f:
        json.dump(geojson_data, f, ensure_ascii=False, indent=2)
    
    print(f"合并后的GeoJSON已保存到: {output_path}")


def main():
    # 获取项目根目录
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)
    
    # 输入目录 - 原始数据
    input_directory = os.path.join(project_root, "data", "raw")
    
    # 输出文件路径 - 处理后的数据
    output_geojson = os.path.join(project_root, "data", "processed", "hefei_map.geojson")
    output_mbtiles = os.path.join(project_root, "data", "processed", "hefei_map.mbtiles")
    
    print("开始处理JSON文件...")
    
    # 读取所有GeoJSON文件
    geojson_list = read_geojson_files(input_directory)
    
    if not geojson_list:
        print("未找到有效的GeoJSON文件")
        return
    
    # 合并GeoJSON数据
    merged_geojson = merge_geojson_features(geojson_list)
    
    # 保存合并后的GeoJSON
    save_merged_geojson(merged_geojson, output_geojson)
    
    # 转换为标准MBTiles格式
    geojson_to_mbtiles(merged_geojson, output_mbtiles)
    
    print("处理完成!")
    print("\n下一步请运行以下命令生成真实的瓦片数据:")
    print("cd scripts && ./convert_to_mbtiles.sh")


if __name__ == "__main__":
    main()