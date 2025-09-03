# 快速开始指南

## 🚀 5分钟启动高精地图可视化

### 前置条件
- Python 3.8+
- tippecanoe (可选，数据已预处理)
- 现代Web浏览器

### 方法一：一键启动 (推荐)
```bash
# 直接启动项目
./start.sh
```

### 方法二：手动启动

#### 步骤1: 数据处理 (如果需要)
```bash
# 处理原始数据 (首次运行或数据更新时)
./process-data.sh
```

#### 步骤2: 启动服务
```bash
# 启动HTTP服务器
python3 scripts/serve_map.py
# 或者使用npm脚本
npm run start
```

#### 步骤3: 访问地图 🗺️
打开浏览器访问：
- **简洁版**：http://localhost:8000/web/view_map.html
- **功能版**：http://localhost:8000/web/map_viewer.html  
- **测试版**：http://localhost:8000/web/test_map.html

## 📂 项目结构说明

```
hefei-gaojingditu/
├── 📁 data/                    # 数据目录
│   ├── raw/                   # 原始数据
│   │   ├── 车道面.json         # 源数据：车道面 (2.4MB)
│   │   └── 车道线.json         # 源数据：车道线 (2.8MB)
│   └── processed/             # 处理后的数据
│       ├── hefei_map.geojson  # 合并后数据 (14MB)
│       └── hefei_map.mbtiles  # 瓦片文件 (148KB)
├── 📁 scripts/                 # 脚本目录
│   ├── merge_json_to_geojson.py   # 数据处理脚本
│   ├── convert_to_mbtiles.sh      # 瓦片转换脚本
│   └── serve_map.py               # HTTP服务器
├── 📁 web/                     # 前端文件
│   ├── map_viewer.html        # 功能丰富版查看器 (12.9KB)
│   ├── view_map.html          # 简洁版查看器 (4.1KB)
│   └── test_map.html          # 测试版查看器 (4.4KB)
└── 配置文件和文档...
```

## 🎨 功能特色

### 📈 数据展示
- ✅ **1,257条车道线** (白色→蓝色, 黄色, 双黄线)
- ✅ **1个车道面** (绿色半透明)
- ✅ **覆盖范围**: 合肥市区域 (117.129648,31.829566,117.145037,31.846805)
- ✅ **数据精度**: 高精度矢量数据，缩放不失真

### 🕰️ 交互功能
- 🔍 **缩放平移**: 鼠标滚轮和拖拽
- 🎛️ **图层控制**: 开关不同图层
- 📍 **自动定位**: 进入页面自动适配到数据区域
- 🖼️ **全屏模式**: 沉浸式查看体验
- 🧭 **导航控件**: 缩放、旋转、重置控件

### ⚡ 技术特点
- 🚀 **高性能**: MBTiles瓦片格式，加载快速
- 🌐 **跨平台**: 支持所有现代浏览器
- 🎯 **精确渲染**: 矢量数据，无限缩放不失真
- 🔧 **易扩展**: 模块化设计，支持自定义开发
- 🛡️ **CORS支持**: 跨域访问支持，便于集成

## 🔧 常用命令

```bash
# 启动项目
./start.sh

# 处理数据
./process-data.sh

# 检查数据状态
npm run check-data

# 清理临时文件
npm run clean

# 测试服务
npm run test

# 备份项目
npm run backup
```

## 🔧 常见问题

### Q: 地图显示空白？
A: 检查服务器是否运行，访问 http://localhost:8000

### Q: 车道线看不清？
A: 白色线已优化为蓝色，提高可见性

### Q: 如何更新数据？
A: 替换JSON文件，重新运行处理脚本

### Q: 支持哪些数据格式？
A: 输入：GeoJSON格式的JSON文件
A: 输出：MBTiles瓦片格式

## 📊 系统架构

```
车道面.json + 车道线.json
          ↓
    merge_json_to_geojson.py
          ↓
    hefei_map.geojson
          ↓
       tippecanoe
          ↓
    hefei_map.mbtiles
          ↓
      serve_map.py
          ↓
    Web地图查看器
```

## 🛠️ 高级配置

### 修改颜色方案
编辑HTML文件中的 `line-color` 配置：
```javascript
'line-color': [
    'case',
    ['==', ['get', 'lineColor'], 'YELLOW'], '#FFD700',
    '#1E90FF'  // 修改这里的颜色值
]
```

### 调整缩放级别
修改 `zoom` 和 `maxZoom` 参数：
```javascript
zoom: 13,        // 初始缩放级别
maxZoom: 15      // 最大缩放级别
```

### 更改服务端口
修改 `serve_map.py` 中的 `PORT` 变量：
```python
PORT = 8080  # 改为其他端口
```

---

**🎉 现在您已经成功部署了高精地图可视化系统！**

如需详细技术文档，请参考：
- [README.md](./README.md) - 完整项目文档
- [TECHNICAL_GUIDE.md](./TECHNICAL_GUIDE.md) - 技术实现详解