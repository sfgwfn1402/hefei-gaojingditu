#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
简单的HTTP服务器，用于查看地图数据
"""

import http.server
import socketserver
import webbrowser
import os
import sys
import sqlite3
import traceback
from typing import Any


# 获取项目根目录
def get_project_root() -> str:
    """获取项目根目录路径"""
    script_dir = os.path.dirname(os.path.abspath(__file__))
    return os.path.dirname(script_dir)


# 设置端口号
PORT = 8000

# 获取项目根目录
project_root = get_project_root()
current_dir = project_root


class CustomHandler(http.server.SimpleHTTPRequestHandler):
    """自定义HTTP请求处理器，支持CORS和MBTiles瓦片服务"""

    def __init__(self, *args: Any, **kwargs: Any) -> None:
        super().__init__(*args, directory=current_dir, **kwargs)

    def end_headers(self) -> None:
        """添加CORS头信息"""
        self.send_header("Access-Control-Allow-Origin", "*")
        self.send_header("Access-Control-Allow-Methods", "GET, OPTIONS")
        self.send_header("Access-Control-Allow-Headers", "*")
        super().end_headers()

    def do_OPTIONS(self) -> None:
        """处理OPTIONS请求"""
        self.send_response(200)
        self.end_headers()

    # 新增：处理MBTiles瓦片请求
    def do_GET(self) -> None:
        """处理GET请求，特别处理MBTiles瓦片请求"""
        # 检查是否为MBTiles瓦片请求（支持多种文件名）
        mbtiles_patterns = ["/hefei_map.mbtiles/", "/hefi_map.mbtiles/"]
        is_mbtiles_request = any(
            pattern in self.path for pattern in mbtiles_patterns
        ) and self.path.endswith(".pbf")

        if is_mbtiles_request:
            try:
                # 解析路径：/{mbtiles_file}/{z}/{x}/{y}.pbf
                # 支持多种MBTiles文件名
                path_parts = self.path.split("/")
                if len(path_parts) < 5:
                    self.send_error(400, "Invalid path format")
                    return

                # 提取MBTiles文件名和坐标
                mbtiles_filename = path_parts[
                    1
                ]  # 例如 'hefei_map.mbtiles' 或 'hefi_map.mbtiles'
                z_str, x_str, y_pbf = path_parts[2], path_parts[3], path_parts[4]
                y_str = y_pbf.split(".")[0]  # 去掉 .pbf 后缀

                # 转换为整数
                try:
                    z, x, y = int(z_str), int(x_str), int(y_str)
                except ValueError:
                    self.send_error(400, "Invalid coordinate format")
                    return

                # TMS 坐标转换：Mapbox 使用 TMS（Tile Matrix Set）坐标系
                tms_y = (2**z - 1) - y

                # 验证坐标范围（支持高精度瓦片15-23级）
                if z < 0 or z > 23 or x < 0 or y < 0:
                    self.send_error(400, "Invalid tile coordinates")
                    return

                # 连接数据库（优先使用hefi_map.mbtiles，回退到hefei_map.mbtiles）
                possible_paths = [
                    os.path.join(current_dir, "data", "processed", "hefi_map.mbtiles"),
                    os.path.join(current_dir, "data", "processed", "hefei_map.mbtiles"),
                    os.path.join(current_dir, mbtiles_filename),  # 直接在根目录查找
                ]

                mbtiles_path = None
                for path in possible_paths:
                    if os.path.exists(path):
                        mbtiles_path = path
                        break

                if not mbtiles_path:
                    print(f"MBTiles file not found. Searched paths: {possible_paths}")
                    self.send_error(404, "MBTiles file not found")
                    return

                with sqlite3.connect(mbtiles_path) as conn:
                    cursor = conn.cursor()
                    cursor.execute(
                        """
                        SELECT tile_data FROM tiles
                        WHERE zoom_level=? AND tile_column=? AND tile_row=?
                    """,
                        (z, x, tms_y),
                    )

                    result = cursor.fetchone()
                    if result:
                        tile_data = result[0]

                        self.send_response(200)
                        self.send_header("Content-Type", "application/x-protobuf")
                        self.send_header("Content-Length", len(tile_data))
                        if tile_data[:2] == b"\x1f\x8b":
                            self.send_header("Content-Encoding", "gzip")
                        self.end_headers()
                        self.wfile.write(tile_data)
                    else:
                        print(f"Tile not found for z={z}, x={x}, y={y} (TMS y={tms_y})")
                        self.send_error(404, "Tile not found")
            except Exception as e:
                print(f"Error serving tile: {e}")
                traceback.print_exc()
                self.send_error(500, "Internal Server Error")
        else:
            super().do_GET()


def main() -> None:
    """主函数：启动HTTP服务器"""
    print(f"正在启动HTTP服务器，端口: {PORT}")
    print(f"工作目录: {current_dir}")

    # 检查必要的文件是否存在
    # 检查MBTiles文件（优先hefi_map.mbtiles）
    mbtiles_found = False
    mbtiles_candidates = [
        os.path.join("data", "processed", "hefi_map.mbtiles"),
        os.path.join("data", "processed", "hefei_map.mbtiles"),
    ]

    for mbtiles_path in mbtiles_candidates:
        full_path = os.path.join(current_dir, mbtiles_path)
        if os.path.exists(full_path):
            print(f"✅ 找到MBTiles文件: {mbtiles_path}")
            mbtiles_found = True
            break

    if not mbtiles_found:
        print(f"⚠️  警告: 未找到MBTiles文件，查找路径: {mbtiles_candidates}")

    # 检查其他必要文件
    other_files = [os.path.join("web", "view_map.html")]
    for file_rel_path in other_files:
        file_path = os.path.join(current_dir, file_rel_path)
        if not os.path.exists(file_path):
            print(f"⚠️  警告: 文件 {file_rel_path} 不存在")

    try:
        with socketserver.TCPServer(("", PORT), CustomHandler) as httpd:
            print(f"服务器启动成功: http://localhost:{PORT}")
            print("按 Ctrl+C 停止服务器")

            # 尝试自动打开浏览器
            try:
                webbrowser.open(f"http://localhost:{PORT}/web/view_map.html")
            except Exception as e:
                print(f"无法自动打开浏览器: {e}")
                print("请手动在浏览器中打开上述地址")

            # 启动服务器
            httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n服务器已停止")
        sys.exit(0)
    except Exception as e:
        print(f"启动服务器时出错: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
