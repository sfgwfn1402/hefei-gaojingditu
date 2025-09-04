#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
合肥车路云项目 - JSON数据合并脚本
将多个JSON文件（hd_cdm.json、hd_cdx.json）合并为单个GeoJSON文件

数据处理流程：
JSON源数据(hd_cdm.json/hd_cdx.json) -> merge_json_to_geojson.py(数据合并)
-> convert_to_mbtiles.sh(tippecanoe瓦片生成) -> 前端展示

功能说明：
- 专注于JSON数据合并和标准化
- 输出符合GeoJSON标准的FeatureCollection
- 不涉及瓦片生成（由convert_to_mbtiles.sh处理）
- 支持多种JSON文件格式的合并
"""

import json
import os
import sys
from pathlib import Path
from typing import Any, Dict, List, Union

# 添加项目根目录到Python路径以支持IDE跳转
PROJECT_ROOT = Path(__file__).parent.parent
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

# 类型定义
GeoJSONFeature = Dict[str, Any]
GeoJSONCollection = Dict[str, Any]
FeatureList = List[GeoJSONFeature]
Statistics = Dict[str, Union[int, Dict[str, int]]]


def read_geojson_files(directory: Union[str, Path]) -> List[GeoJSONCollection]:
    """
    读取指定目录中的所有GeoJSON文件

    Args:
        directory: 包含GeoJSON文件的目录路径

    Returns:
        包含所有GeoJSON数据的列表

    Raises:
        FileNotFoundError: 当目录不存在时
        json.JSONDecodeError: 当JSON文件格式错误时
    """
    directory_path = Path(directory)
    if not directory_path.exists():
        raise FileNotFoundError(f"目录不存在: {directory}")

    geojson_data: List[GeoJSONCollection] = []

    # 获取目录中的所有.json文件
    json_files = [
        f for f in directory_path.iterdir() if f.suffix == ".json" and f.is_file()
    ]

    print(f"找到 {len(json_files)} 个JSON文件")

    for json_file in json_files:
        print(f"正在读取 {json_file.name}...")

        try:
            with open(json_file, "r", encoding="utf-8") as f:
                data = json.load(f)
                geojson_data.append(data)
                feature_count = len(data.get("features", []))
                print(f"  成功读取 {feature_count} 个要素")
        except (json.JSONDecodeError, UnicodeDecodeError) as e:
            print(f"  读取 {json_file.name} 时出错: {e}")
            continue
        except Exception as e:
            print(f"  读取 {json_file.name} 时出现未知错误: {e}")
            continue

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
        if "features" in geojson:
            merged_features.extend(geojson["features"])
        else:
            # 如果是单个要素而不是FeatureCollection
            merged_features.append(geojson)

    # 创建合并后的GeoJSON对象
    merged_geojson = {"type": "FeatureCollection", "features": merged_features}

    print(f"合并完成，总共 {len(merged_features)} 个要素")
    return merged_geojson


def validate_geojson(geojson_data: Dict[Any, Any]) -> bool:
    """
    验证GeoJSON数据格式是否正确

    Args:
        geojson_data: 待验证的GeoJSON数据

    Returns:
        验证是否成功
    """
    try:
        # 检查必要字段
        if geojson_data.get("type") != "FeatureCollection":
            return False

        if "features" not in geojson_data:
            return False

        # 检查要素格式
        features = geojson_data["features"]
        for feature in features:
            if not isinstance(feature, dict):
                return False
            if feature.get("type") != "Feature":
                return False
            if "geometry" not in feature or "properties" not in feature:
                return False

        return True

    except Exception:
        return False


def get_geojson_statistics(geojson_data: Dict[Any, Any]) -> Dict[str, Any]:
    """
    获取GeoJSON数据的统计信息

    Args:
        geojson_data: GeoJSON数据

    Returns:
        统计信息字典
    """
    stats = {
        "total_features": 0,
        "geometry_types": {},
        "has_properties": 0,
        "coordinate_count": 0,
    }

    if "features" not in geojson_data:
        return stats

    features = geojson_data["features"]
    stats["total_features"] = len(features)

    for feature in features:
        # 统计几何类型
        if "geometry" in feature and feature["geometry"]:
            geom_type = feature["geometry"].get("type", "Unknown")
            stats["geometry_types"][geom_type] = (
                stats["geometry_types"].get(geom_type, 0) + 1
            )

            # 统计坐标数量
            if "coordinates" in feature["geometry"]:
                coords = feature["geometry"]["coordinates"]
                if isinstance(coords, list):
                    stats["coordinate_count"] += _count_coordinates(coords)

        # 统计属性
        if "properties" in feature and feature["properties"]:
            stats["has_properties"] += 1

    return stats


def _count_coordinates(coords: Any) -> int:
    """
    递归统计坐标数量
    """
    if not isinstance(coords, list):
        return 0

    if (
        len(coords) == 2
        and isinstance(coords[0], (int, float))
        and isinstance(coords[1], (int, float))
    ):
        return 1

    count = 0
    for item in coords:
        count += _count_coordinates(item)
    return count


def save_merged_geojson(geojson_data: Dict[Any, Any], output_path: str) -> None:
    """
    保存合并后的GeoJSON数据到文件

    Args:
        geojson_data: 合并后的GeoJSON数据
        output_path: 输出文件路径
    """
    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(geojson_data, f, ensure_ascii=False, indent=2)

    print(f"合并后的GeoJSON已保存到: {output_path}")


def main() -> None:
    """
    主函数 - 处理JSON数据合并流程
    """
    print("🚀 开始合并JSON数据...")

    # 获取项目根目录
    script_dir = os.path.dirname(os.path.abspath(__file__))
    project_root = os.path.dirname(script_dir)

    # 输入目录 - 原始数据
    input_directory = os.path.join(project_root, "data", "raw")

    # 输出文件路径 - 处理后的数据
    output_geojson = os.path.join(
        project_root, "data", "processed", "hefei_map.geojson"
    )

    # 检查输入目录
    if not os.path.exists(input_directory):
        print(f"❌ 输入目录不存在: {input_directory}")
        return

    # 检查输出目录并创建（如果不存在）
    output_dir = os.path.dirname(output_geojson)
    if not os.path.exists(output_dir):
        os.makedirs(output_dir)
        print(f"✅ 已创建输出目录: {output_dir}")

    print(f"📂 输入目录: {input_directory}")
    print(f"📁 输出文件: {output_geojson}")
    print()

    # 读取所有GeoJSON文件
    geojson_list = read_geojson_files(input_directory)

    if not geojson_list:
        print("❌ 未找到有效的JSON文件")
        print("💡 请确保以下文件存在:")
        print(f"   - {input_directory}/hd_cdm.json")
        print(f"   - {input_directory}/hd_cdx.json")
        return

    # 合并GeoJSON数据
    print(f"🔧 正在合并 {len(geojson_list)} 个文件的数据...")
    merged_geojson = merge_geojson_features(geojson_list)

    # 验证合并结果
    if not validate_geojson(merged_geojson):
        print("❌ 合并结果验证失败，输出的GeoJSON格式不正确")
        return

    # 获取统计信息
    stats = get_geojson_statistics(merged_geojson)
    print("📊 数据统计:")
    print(f"   总要素数: {stats['total_features']}")
    print(f"   几何类型: {stats['geometry_types']}")
    print(f"   有属性的要素: {stats['has_properties']}")
    print(f"   坐标点数: {stats['coordinate_count']}")

    # 保存合并后的GeoJSON
    save_merged_geojson(merged_geojson, output_geojson)

    print()
    print("✅ JSON数据合并完成!")
    print()
    print("🔄 下一步请运行以下命令生成MBTiles矢量瓦片:")
    print("   cd scripts && ./convert_to_mbtiles.sh")
    print()
    print("💡 或者使用完整流程:")
    print("   1. python3 scripts/merge_json_to_geojson.py   # 已完成")
    print("   2. ./scripts/convert_to_mbtiles.sh          # 请执行")
    print("   3. python3 scripts/serve_map.py            # 启动服务")


if __name__ == "__main__":
    main()
