# 合肥高精地图数据可视化系统

<div align="center">

![License](https://img.shields.io/badge/license-MIT-blue.svg)
![Python](https://img.shields.io/badge/python-3.8%2B-blue.svg)
![MapLibre](https://img.shields.io/badge/MapLibre%20GL%20JS-2.4.0-green.svg)

**从高精地图 JSON 源数据到 Web 地图可视化的完整解决方案**

[快速开始](#快速开始) • [详细指南](docs/PROJECT_GUIDE.md) • [开发文档](docs/DEVELOPER_GUIDE.md) • [安装指南](INSTALL.md)

</div>

## ✨ 项目亮点

- 🗺️ **完整工作流**: JSON → GeoJSON → MBTiles → Web 可视化
- 🚀 **开箱即用**: 一键数据处理和服务启动
- 🎨 **多种查看器**: 功能版、简洁版、测试版满足不同需求
- 📦 **标准化结构**: 规范的目录组织和配置管理
- 🔧 **易于扩展**: 模块化设计，支持自定义开发

## 📋 系统要求

- **Python**: 3.8+
- **tippecanoe**: 推荐安装（瓦片生成）
- **浏览器**: Chrome 60+, Firefox 60+, Safari 12+, Edge 79+
- **磁盘空间**: 500MB+ 可用空间
- **内存**: 4GB+ RAM 推荐

## 🚀 特色功能

### 🗺️ 数据展示

- ✅ **1,258 个地理要素**: 1,257 条车道线 + 1 个车道面
- ✅ **多种线型**: 白色线、黄色线、双黄线支持
- ✅ **高精度**: WGS84 坐标系，精确到车道级别
- ✅ **实时渲染**: 矢量数据，无限缩放不失真
- ✅ **QGIS 兼容**: 标准 MBTiles 格式，支持专业 GIS 软件

### 🎛️ 交互控制

- 🔍 **智能缩放**: 0-16 级缩放，自适应细节层次
- 🖱️ **流畅操作**: 鼠标拖拽、滚轮缩放、触摸手势
- 🎛️ **图层管理**: 独立控制车道线、车道面、底图显示
- 🖼️ **沉浸体验**: 全屏模式、自动定位、平滑动画

### ⚡ 性能优化

- 🚀 **闪电加载**: MBTiles 瓦片格式，148KB 存储显示 14MB 数据
- 📊 **智能缓存**: 浏览器缓存 + HTTP 缓存头优化
- 🎯 **精确加载**: 按需加载瓦片，节省带宽
- 🔄 **实时渲染**: GPU 加速，流畅不卡顿

### 🔧 技术亮点

- 🌐 **跨平台**: 支持所有主流浏览器和操作系统
- 🔌 **高兼容**: MapLibre GL JS + Mapbox GL JS 双引擎支持
- 🛡️ **安全稳定**: CORS 支持、错误处理、日志监控
- 🧩 **易扩展**: 模块化设计，支持二次开发

## 📋 优化后的代码架构

### 🔄 数据处理流水线设计原则

本项目严格遵循 **单一职责原则** 和 **管道-过滤器架构模式**，每个脚本专注于特定的数据处理步骤：

```mermaid
graph TB
    subgraph "🗂️ 原始数据层"
        A[hd_cdm.json<br/>2.4MB]
        B[hd_cdx.json<br/>2.8MB]
    end

    subgraph "🔧 数据处理管道"
        C["📝 merge_json_to_geojson.py<br/>专职：JSON数据合并"]
        D["🔨 convert_to_mbtiles.sh<br/>专职：tippecanoe瓦片生成"]
    end

    subgraph "📦 处理后数据层"
        E[hefei_map.geojson<br/>5.2MB 标准GeoJSON]
        F[hefei_map.mbtiles<br/>148KB 矢量瓦片]
    end

    subgraph "🌐 服务与展示层"
        G[serve_map.py<br/>HTTP瓦片服务]
        H[MapLibre GL JS<br/>前端地图渲染]
    end

    A --> C
    B --> C
    C --> E
    E --> D
    D --> F
    F --> G
    G --> H
```

### 🏗️ 架构优化亮点

#### ✅ 职责分离

- **`merge_json_to_geojson.py`**: 专注于 JSON 数据读取、验证、合并和标准化
- **`convert_to_mbtiles.sh`**: 专注于 tippecanoe 矢量瓦片生成和元数据管理
- **`serve_map.py`**: 专注于 HTTP 服务和瓦片分发

#### ✅ 流程标准化

```bash
# 标准3步工作流程
1. python3 scripts/merge_json_to_geojson.py   # 数据合并
2. ./scripts/convert_to_mbtiles.sh           # 瓦片生成
3. python3 scripts/serve_map.py             # 服务启动
```

#### ✅ 代码清晰度

- 移除重复的 JSON 合并逻辑
- 每个脚本都有明确的输入输出
- 完整的错误处理和用户提示
- 详细的执行日志和统计信息

#### ✅ 可维护性

- 模块化设计，便于独立测试和调试
- 标准化的文件路径和命名规范
- 完整的依赖检查和环境验证

### 🔍 技术选型说明

| 处理步骤     | 工具选择      | 选择原因                       |
| ------------ | ------------- | ------------------------------ |
| **数据合并** | Python + json | 灵活的数据处理、完整的错误处理 |
| **瓦片生成** | tippecanoe    | 业界标准、高效压缩、QGIS 兼容  |
| **服务部署** | Python HTTP   | 轻量级、零依赖、跨平台支持     |

## 数据流转流程

### 1. 源数据格式

**输入数据：**

- `hd_cdm.json` - 包含车道面几何数据的 GeoJSON 文件
- `hd_cdx.json` - 包含车道线几何数据的 GeoJSON 文件

**数据特征：**

- 坐标系统：WGS84 (EPSG:4326)
- 数据范围：合肥市区域 (117.129648,31.829566,117.145037,31.846805)
- 要素类型：LineString(车道线), Polygon(车道面)

### 2. 数据预处理

#### 2.1 数据合并

使用 Python 脚本将多个 JSON 文件合并为单个 GeoJSON 文件：

```
# merge_json_to_geojson.py
# 1. 读取hd_cdm.json和hd_cdx.json
# 2. 验证数据格式和坐标系
# 3. 合并要素到统一的GeoJSON结构
# 4. 输出 hefei_map.geojson
```

**执行命令：**

```bash
python3 merge_json_to_geojson.py
```

#### 2.2 数据属性

合并后的 GeoJSON 包含以下属性：

- `id`: 要素唯一标识符
- `lineColor`: 车道线颜色 (WHITE, YELLOW, YELLOW WHITE)
- `lineType`: 车道线类型 (SOLID, BROKEN, DOUBLE BROKEN, BROKEN SOLID)

### 3. 瓦片数据生成

#### 3.1 MBTiles 转换

使用 tippecanoe 工具将 GeoJSON 转换为 MBTiles 瓦片格式：

```bash
# convert_to_mbtiles.sh
tippecanoe -o hefei_map.mbtiles \
    --force \
    -zg \
    --drop-densest-as-needed \
    --extend-zooms-if-still-dropping \
    hefei_map.geojson
```

**参数说明：**

- `-o`: 输出文件名
- `--force`: 强制覆盖现有文件
- `-zg`: 自动计算最佳缩放级别
- `--drop-densest-as-needed`: 在密集区域优化数据
- `--extend-zooms-if-still-dropping`: 扩展缩放级别

#### 3.2 瓦片数据结构

生成的 MBTiles 包含：

- **缩放级别**: 0-16 级
- **瓦片分布**:
  - Z13: 2 个瓦片
  - Z14: 4 个瓦片
  - Z15: 6 个瓦片
  - Z16: 12 个瓦片
- **数据层**: hefei_map
- **文件大小**: ~148KB

### 4. 服务端部署

#### 4.1 Python HTTP 服务器

```
# serve_map.py
class CustomHandler(http.server.SimpleHTTPRequestHandler):
    # 处理MBTiles瓦片请求
    # 支持CORS跨域访问
    # TMS坐标系转换
```

**功能特性：**

- 瓦片服务：`/hefei_map.mbtiles/{z}/{x}/{y}.pbf`
- CORS 支持：允许跨域访问
- 坐标转换：TMS 坐标系自动转换
- 错误处理：优雅处理缺失瓦片

**启动服务：**

```bash
cd /Users/duwei/workspace/wanji/hefei-gaojingditu
python3 serve_map.py
```

### 5. 前端可视化

#### 5.1 地图查看器配置

项目提供三种查看器：

##### 功能丰富版 (map_viewer.html)

- **地图库**: MapLibre GL JS
- **功能**: 完整的图层控制、图例、数据统计
- **访问**: http://localhost:8000/map_viewer.html

##### 简洁版 (view_map.html)

- **地图库**: Mapbox GL JS
- **功能**: 基础地图显示和导航控件
- **访问**: http://localhost:8000/view_map.html

##### 测试版 (test_map.html)

- **地图库**: Mapbox GL JS
- **功能**: 调试和状态监控
- **访问**: http://localhost:8000/test_map.html

#### 5.2 样式配置

**车道线颜色映射：**

```
'line-color': [
    'case',
    ['==', ['get', 'lineColor'], 'YELLOW'],
    '#FFD700', // 黄色车道线
    ['==', ['get', 'lineColor'], 'YELLOW WHITE'],
    '#FFD700', // 黄白线（处理为黄色）
    '#1E90FF'  // 白色车道线改为深天蓝色（提高可见性）
]
```

**显示层级：**

1. OSM 底图层
2. 车道线层 (vector)
3. 车道面层 (fill)
4. 数据边界层 (可选)

## 快速开始

### 环境要求

- Python 3.8+
- tippecanoe (可选，用于瓦片生成)
- 现代 Web 浏览器

### 安装依赖

```bash
# 安装tippecanoe (macOS)
brew install tippecanoe

# 或 Ubuntu/Debian
sudo apt-get install tippecanoe
```

### 快速启动

1. **处理数据** (如果是首次运行)

   ```bash
   ./process-data.sh
   ```

2. **启动服务器**

   ```bash
   ./start.sh
   ```

3. **访问页面**
   - 功能版: http://localhost:8000/web/map_viewer.html
   - 简洁版: http://localhost:8000/web/view_map.html
   - 测试版: http://localhost:8000/web/test_map.html

## 🗺️ QGIS 中使用

### 直接加载 MBTiles

现在生成的 `hefei_map.mbtiles` 文件完全兼容 QGIS：

1. **拖拽加载**：直接将 MBTiles 文件拖到 QGIS 窗口
2. **添加图层**：图层 → 添加图层 → 添加矢量图层
3. **浏览器面板**：在浏览器中右键 MBTiles 文件

### MBTiles 文件信息

- **文件大小**: 143KB (包含 1,258 个要素)
- **缩放级别**: 8-16 级矢量瓦片
- **数据格式**: 标准 PBF (Protocol Buffer) 格式
- **坐标系**: WGS84 (EPSG:4326)

详细使用指南请参考：[QGIS 使用指南](docs/QGIS_GUIDE.md)

## 技术特性

### 数据特性

- **要素总数**: 1,258 个
- **车道线**: 1,257 个 (白色/黄色/双黄线)
- **车道面**: 1 个
- **数据精度**: 高精度矢量数据

### 性能优化

- **瓦片缓存**: MBTiles 格式高效存储
- **自动适配**: 智能缩放级别选择
- **懒加载**: 按需加载瓦片数据
- **压缩**: gzip 压缩瓦片数据

### 用户体验

- **自动定位**: 页面加载后自动定位到数据区域
- **平滑动画**: 2 秒动画过渡效果
- **图层控制**: 可开关不同图层显示
- **响应式**: 支持不同屏幕尺寸

## 故障排除

### 常见问题

1. **地图显示空白**

   - 检查服务器是否运行在 8000 端口
   - 验证 MBTiles 文件是否存在
   - 查看浏览器控制台错误信息

2. **瓦片 404 错误**

   - 确认初始缩放级别不超过 15 级
   - 检查瓦片坐标是否在数据范围内

3. **颜色显示问题**
   - 白色车道线已优化为蓝色显示
   - 检查 CSS 样式和地图配置

### 调试方法

1. **服务器日志**

   ```bash
   # 查看服务器输出日志
   python3 serve_map.py
   ```

2. **浏览器开发者工具**

   - Network 面板：检查瓦片请求
   - Console 面板：查看 JavaScript 错误
   - Sources 面板：调试地图配置

3. **瓦片验证**
   ```bash
   # 测试瓦片请求
   curl http://localhost:8000/hefei_map.mbtiles/13/6761/4860.pbf
   ```

## 扩展开发

### 添加新图层

1. 修改 GeoJSON 源数据
2. 重新生成 MBTiles
3. 更新地图样式配置
4. 添加图层控制界面

### 自定义样式

1. 编辑地图样式 JSON
2. 调整颜色和线宽配置
3. 更新图例说明

### 性能优化

1. 调整 tippecanoe 参数
2. 优化瓦片大小和缓存策略
3. 实现 CDN 分发

## 🚀 部署指南

### 🔄 快速部署

```bash
# 1. 克隆项目
git clone <项目地址>
cd hefei-gaojingditu

# 2. 安装依赖 (macOS)
brew install tippecanoe

# 3. 设置权限
chmod +x *.sh scripts/*.sh

# 4. 一键启动
./start.sh
```

### 🔧 环境准备

#### macOS

```bash
# 安装 Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 安装依赖
brew install python@3.9 tippecanoe
```

#### Ubuntu/Debian

```bash
# 更新包管理器
sudo apt update

# 安装依赖
sudo apt install python3 python3-pip tippecanoe
```

### 🐳 Docker 部署

```
# Dockerfile
FROM python:3.9-slim

# 安装系统依赖
RUN apt-get update && apt-get install -y \
    tippecanoe \
    && rm -rf /var/lib/apt/lists/*

# 设置工作目录
WORKDIR /app

# 复制项目文件
COPY . .

# 设置执行权限
RUN chmod +x *.sh scripts/*.sh

# 暴露端口
EXPOSE 8000

# 启动服务
CMD ["./start.sh"]
```

```bash
# 构建和运行
docker build -t hefei-map .
docker run -p 8000:8000 hefei-map
```

### 🌐 生产部署

#### systemd 服务

```
# /etc/systemd/system/hefei-map.service
[Unit]
Description=Hefei Map Visualization Service
After=network.target

[Service]
Type=simple
User=www-data
WorkingDirectory=/opt/hefei-gaojingditu
ExecStart=/opt/hefei-gaojingditu/start.sh
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

```bash
# 启用服务
sudo systemctl enable hefei-map
sudo systemctl start hefei-map
sudo systemctl status hefei-map
```

## 项目文件结构

```
hefei-gaojingditu/
├── data/                    # 数据目录
│   ├── raw/                 # 原始数据
│   │   ├── hd_cdm.json      # 源数据：车道面
│   │   └── hd_cdx.json      # 源数据：车道线
│   └── processed/           # 处理后的数据
│       ├── hefei_map.geojson      # 合并后的GeoJSON
│       ├── hefei_map.mbtiles      # 生成的瓦片文件
│       └── merged_output.*        # 中间处理文件
├── scripts/                 # 脚本目录
│   ├── merge_json_to_geojson.py    # 数据处理脚本
│   ├── convert_to_mbtiles.sh      # 瓦片转换脚本
│   └── serve_map.py               # HTTP服务器
├── web/                     # 前端文件
│   ├── map_viewer.html      # 功能丰富版查看器
│   ├── view_map.html        # 简洁版查看器
│   └── test_map.html        # 测试版查看器
├── docs/                    # 文档目录
│   ├── TECHNICAL_GUIDE.md   # 技术指南
│   └── QUICK_START.md       # 快速开始
├── config/                  # 配置目录
├── assets/                  # 资源目录
├── .env.example             # 环境配置示例
├── .gitignore              # Git忽略文件
├── package.json            # 项目配置
├── requirements.txt        # Python依赖
├── start.sh                # 启动脚本
├── process-data.sh         # 数据处理脚本
└── README.md               # 项目文档
```

---

## 联系信息

如有问题或建议，请通过以下方式联系：

- 项目地址: /Users/duwei/workspace/wanji/hefei-gaojingditu
- 技术栈: Python + tippecanoe + MapLibre GL JS
- 数据格式: GeoJSON → MBTiles → Web 地图

**最后更新**: 2025 年 9 月
