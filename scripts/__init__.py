# scripts模块初始化文件
# 用于支持IDE代码跳转和智能提示

"""
合肥高精地图数据可视化系统 - 脚本模块

包含的模块：
- merge_json_to_geojson: JSON数据合并处理
- serve_map: HTTP地图服务器
- convert_to_mbtiles: Shell脚本调用接口
"""

from typing import Final

__version__: Final[str] = "1.0.0"
__author__: Final[str] = "wanji"

# 为了避免循环导入和减少启动时间，移除自动导入
# 使用时请直接导入：from scripts import merge_json_to_geojson
