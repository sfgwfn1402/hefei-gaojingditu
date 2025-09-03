# 合肥高精地图可视化系统使用指南

## 项目简介

这是一个用于可视化合肥高精地图数据的完整系统，包含从原始JSON数据处理到Web地图展示的全流程。

## 系统组成

### 🗂️ 目录结构
```
hefei-gaojingditu/
├── data/                    # 数据目录
│   ├── raw/                 # 原始数据
│   │   ├── 车道面.json      # 源数据：车道面
│   │   └── 车道线.json      # 源数据：车道线
│   └── processed/           # 处理后的数据
│       ├── hefei_map.geojson      # 合并后的GeoJSON
│       ├── hefei_map.mbtiles      # 生成的瓦片文件
│       └── merged_output.*        # 中间处理文件
├── scripts/                 # 脚本目录
│   ├── merge_json_to_geojson.py   # 数据处理脚本
│   ├── convert_to_mbtiles.sh      # 瓦片转换脚本
│   └── serve_map.py               # HTTP服务器
├── web/                     # 前端文件
│   ├── map_viewer.html      # 功能丰富版查看器
│   ├── view_map.html        # 简洁版查看器
│   └── test_map.html        # 测试版查看器
├── docs/                    # 文档目录
└── 配置文件和脚本...
```

### 🔄 数据处理流程

```mermaid
graph LR
    A[车道面.json] --> C[数据处理脚本]
    B[车道线.json] --> C
    C --> D[hefei_map.geojson]
    D --> E[tippecanoe转换]
    E --> F[hefei_map.mbtiles]
    F --> G[Python HTTP服务器]
    G --> H[Web地图查看器]
```

## 快速开始

### 1. 环境准备
```bash
# 检查Python版本 (需要3.8+)
python3 --version

# 安装tippecanoe (可选，用于瓦片生成)
# macOS
brew install tippecanoe

# Ubuntu/Debian
sudo apt-get install tippecanoe
```

### 2. 项目初始化
```bash
# 进入项目目录
cd /Users/duwei/workspace/wanji/hefei-gaojingditu

# 给脚本添加执行权限
chmod +x *.sh scripts/*.sh
```

### 3. 数据处理 (首次运行)
```bash
# 处理原始数据并生成瓦片
./process-data.sh
```

### 4. 启动服务
```bash
# 启动Web服务器
./start.sh
```

### 5. 访问地图
- **功能丰富版**: http://localhost:8000/web/map_viewer.html
- **简洁版**: http://localhost:8000/web/view_map.html  
- **测试版**: http://localhost:8000/web/test_map.html

## 详细操作

### 数据处理详解

1. **原始数据准备**
   - 确保 `data/raw/` 目录下有 `车道线.json` 和 `车道面.json` 文件
   - 这些文件包含高精地图的原始几何数据

2. **数据合并**
   ```bash
   python3 scripts/merge_json_to_geojson.py
   ```
   - 将多个JSON文件合并为单个GeoJSON
   - 输出: `data/processed/merged_output.geojson`

3. **瓦片生成**
   ```bash
   ./scripts/convert_to_mbtiles.sh
   ```
   - 使用tippecanoe将GeoJSON转换为MBTiles格式
   - 输出: `data/processed/hefei_map.mbtiles`

### 服务器配置

服务器配置在 `scripts/serve_map.py` 中：
- **端口**: 8000
- **瓦片服务**: `/hefei_map.mbtiles/{z}/{x}/{y}.pbf`
- **CORS**: 已启用，支持跨域访问
- **坐标系**: 自动处理TMS坐标转换

### 地图查看器特性

| 查看器版本 | 特色功能 | 使用场景 |
|-----------|----------|----------|
| **map_viewer.html** | 完整图层控制、图例、数据统计 | 功能演示、详细分析 |
| **view_map.html** | 简洁界面、基础导航 | 日常查看、快速预览 |
| **test_map.html** | 调试信息、状态监控 | 开发测试、问题诊断 |

## 配置说明

### 环境变量
复制 `.env.example` 到 `.env` 并根据需要修改：
```bash
cp .env.example .env
```

主要配置项：
```
HOST=localhost
PORT=8000
MAP_CENTER_LON=117.138977
MAP_CENTER_LAT=31.833233
MAP_INITIAL_ZOOM=13
```

### 地图数据范围
- **坐标系**: WGS84 (EPSG:4326)
- **数据范围**: 117.129648,31.829566,117.145037,31.846805
- **缩放级别**: 0-16级
- **最佳显示**: 13-15级

## 故障排除

### 常见问题

1. **地图显示空白**
   ```bash
   # 检查服务器是否运行
   curl http://localhost:8000/web/view_map.html
   
   # 检查瓦片文件是否存在
   ls -la data/processed/hefei_map.mbtiles
   ```

2. **瓦片404错误**
   - 确认缩放级别在有效范围内
   - 检查浏览器开发者工具的Network面板
   - 验证瓦片坐标是否在数据范围内

3. **数据处理失败**
   ```bash
   # 检查原始数据文件
   ls -la data/raw/*.json
   
   # 重新处理数据
   ./process-data.sh
   ```

### 调试方法

1. **服务器日志**
   服务器运行时会输出详细日志，包括：
   - 瓦片请求信息
   - 错误处理情况
   - 文件访问状态

2. **浏览器调试**
   - **Network面板**: 检查瓦片请求
   - **Console面板**: 查看JavaScript错误
   - **Sources面板**: 调试地图配置

3. **瓦片验证**
   ```bash
   # 测试瓦片请求
   curl http://localhost:8000/hefei_map.mbtiles/13/6761/4860.pbf
   ```

## 开发扩展

### 添加新数据

1. 将新的JSON文件放入 `data/raw/` 目录
2. 修改 `scripts/merge_json_to_mbtiles.py` 以处理新文件
3. 重新运行数据处理流程

### 自定义样式

编辑地图查看器中的样式配置：
```javascript
'line-color': [
    'case',
    ['==', ['get', 'lineColor'], 'YELLOW'],
    '#FFD700', // 黄色车道线
    ['==', ['get', 'lineColor'], 'YELLOW WHITE'],
    '#FFD700', // 黄白线
    '#1E90FF'  // 白色车道线改为深天蓝色
]
```

### 性能优化

1. **调整tippecanoe参数**
   编辑 `scripts/convert_to_mbtiles.sh` 中的转换参数

2. **优化瓦片缓存**
   配置HTTP缓存头以提高加载速度

3. **实现CDN分发**
   将瓦片文件部署到CDN以提高访问速度

## 技术参考

- **MapLibre GL JS**: https://maplibre.org/maplibre-gl-js-docs/
- **Tippecanoe**: https://github.com/mapbox/tippecanoe
- **MBTiles规范**: https://github.com/mapbox/mbtiles-spec

---

## 联系信息

**项目路径**: /Users/duwei/workspace/wanji/hefei-gaojingditu  
**技术栈**: Python + tippecanoe + MapLibre GL JS  
**数据格式**: GeoJSON → MBTiles → Web地图  

**最后更新**: 2025年9月3日