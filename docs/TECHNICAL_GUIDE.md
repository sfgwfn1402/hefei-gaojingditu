# 高精地图数据处理技术文档

## 数据处理完整流程

根据数据处理流程规范，完整的数据处理流程如下：

```mermaid
flowchart LR
    A[车道面.json] --> C[数据合并]
    B[车道线.json] --> C
    C --> D[merge_json_to_mbtiles.py]
    D --> E[hefei_map.geojson]
    E --> F[tippecanoe转换]
    F --> G[hefei_map.mbtiles]
    G --> H[HTTP服务]
    H --> I[前端可视化]
    
    subgraph "原始数据"
        A
        B
    end
    
    subgraph "数据处理"
        C
        D
        E
    end
    
    subgraph "瓦片生成"
        F
        G
    end
    
    subgraph "服务层"
        H
    end
    
    subgraph "展示层"
        I
    end
```

## 1. 数据处理流程详解

### 1.1 源数据分析

#### JSON数据结构
```json
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature",
      "geometry": {
        "type": "LineString", // 或 "Polygon"
        "coordinates": [[lng, lat], [lng, lat], ...]
      },
      "properties": {
        "id": "唯一标识符",
        "lineColor": "WHITE|YELLOW|YELLOW WHITE",
        "lineType": "SOLID|BROKEN|DOUBLE BROKEN|BROKEN SOLID"
      }
    }
  ]
}
```

#### 数据验证检查点
1. **坐标系验证**: 确保使用WGS84坐标系
2. **几何有效性**: 检查线段和多边形的有效性
3. **属性完整性**: 验证必需属性字段
4. **数据范围**: 确认在合肥市区域内

### 1.2 数据合并处理

#### Python实现核心逻辑
```python
def merge_geojson_files(input_files, output_file):
    """
    合并多个GeoJSON文件为单个文件
    """
    merged_features = []
    
    for file_path in input_files:
        with open(file_path, 'r', encoding='utf-8') as f:
            data = json.load(f)
            
        # 验证数据格式
        if data.get('type') != 'FeatureCollection':
            raise ValueError(f"无效的GeoJSON格式: {file_path}")
            
        # 处理要素
        for feature in data.get('features', []):
            # 数据清洗和标准化
            processed_feature = process_feature(feature)
            merged_features.append(processed_feature)
    
    # 输出合并结果
    output_data = {
        "type": "FeatureCollection",
        "features": merged_features
    }
    
    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(output_data, f, ensure_ascii=False, indent=2)
```

### 1.3 属性字段映射

| 原始字段 | 标准字段 | 值域 | 说明 |
|---------|---------|------|------|
| 车道线颜色 | lineColor | WHITE, YELLOW, YELLOW WHITE | 标准化颜色值 |
| 车道线类型 | lineType | SOLID, BROKEN, DOUBLE BROKEN | 标准化类型值 |
| 要素ID | id | 数字 | 唯一标识符 |

## 2. MBTiles生成详解

### 2.1 Tippecanoe参数详解

```bash
tippecanoe -o hefei_map.mbtiles \
    --force \                          # 强制覆盖现有文件
    -zg \                             # 自动计算缩放级别
    --drop-densest-as-needed \        # 在密集区域简化数据
    --extend-zooms-if-still-dropping \ # 扩展缩放级别
    --minimum-zoom=0 \                # 最小缩放级别
    --maximum-zoom=16 \               # 最大缩放级别
    --layer=hefei_map \               # 图层名称
    hefei_map.geojson
```

### 2.2 缩放级别策略

| 缩放级别 | 瓦片数量 | 详细程度 | 用途 |
|---------|---------|---------|------|
| 0-10 | 1-2个 | 概览 | 全局预览 |
| 11-13 | 2-4个 | 中等 | 区域浏览 |
| 14-15 | 4-6个 | 详细 | 街道级别 |
| 16 | 12个 | 最详细 | 车道级别 |

### 2.3 瓦片优化策略

#### 数据简化规则
```json
{
  "strategies": [
    {"tiny_polygons": 1},  // 0-4级：移除微小多边形
    {},                    // 5-16级：保持完整数据
  ]
}
```

#### 几何简化
- **低缩放级别**: 简化几何形状，减少节点
- **高缩放级别**: 保持原始精度
- **边界处理**: 确保瓦片边界的几何连续性

## 3. 服务端实现

### 3.1 瓦片服务架构

```python
class MBTilesHandler:
    def get_tile(self, z, x, y):
        """
        获取指定坐标的瓦片数据
        """
        # TMS坐标转换
        tms_y = (2**z - 1) - y
        
        # 数据库查询
        with sqlite3.connect(mbtiles_path) as conn:
            cursor = conn.cursor()
            cursor.execute("""
                SELECT tile_data FROM tiles 
                WHERE zoom_level=? AND tile_column=? AND tile_row=?
            """, (z, x, tms_y))
            
            result = cursor.fetchone()
            return result[0] if result else None
```

### 3.2 CORS配置

```python
def end_headers(self):
    self.send_header('Access-Control-Allow-Origin', '*')
    self.send_header('Access-Control-Allow-Methods', 'GET, OPTIONS')
    self.send_header('Access-Control-Allow-Headers', '*')
    super().end_headers()
```

### 3.3 错误处理

```python
def handle_tile_request(self, path):
    try:
        # 解析瓦片坐标
        z, x, y = parse_tile_path(path)
        
        # 验证坐标范围
        if not is_valid_tile_coordinate(z, x, y):
            return self.send_error(400, "Invalid tile coordinates")
            
        # 获取瓦片数据
        tile_data = self.get_tile(z, x, y)
        
        if tile_data:
            self.send_tile_response(tile_data)
        else:
            self.send_error(404, "Tile not found")
            
    except Exception as e:
        logging.error(f"Tile request error: {e}")
        self.send_error(500, "Internal Server Error")
```

## 4. 前端地图配置

### 4.1 MapLibre GL样式配置

```javascript
const mapStyle = {
    version: 8,
    sources: {
        'hefei-map': {
            type: 'vector',
            tiles: ['http://localhost:8000/hefei_map.mbtiles/{z}/{x}/{y}.pbf'],
            minzoom: 0,
            maxzoom: 16
        },
        'osm': {
            type: 'raster',
            tiles: ['https://a.tile.openstreetmap.org/{z}/{x}/{y}.png'],
            tileSize: 256
        }
    },
    layers: [
        // 底图层
        {
            id: 'osm-layer',
            type: 'raster',
            source: 'osm'
        },
        // 车道线层
        {
            id: 'lane-lines',
            type: 'line',
            source: 'hefei-map',
            'source-layer': 'hefei_map',
            filter: ['==', ['geometry-type'], 'LineString'],
            paint: {
                'line-color': [
                    'case',
                    ['==', ['get', 'lineColor'], 'YELLOW'], '#FFD700',
                    ['==', ['get', 'lineColor'], 'YELLOW WHITE'], '#FFD700',
                    '#1E90FF'  // 白色线改为蓝色
                ],
                'line-width': [
                    'interpolate', ['linear'], ['zoom'],
                    10, 1,
                    16, 3
                ]
            }
        },
        // 车道面层
        {
            id: 'lane-polygons',
            type: 'fill',
            source: 'hefei-map',
            'source-layer': 'hefei_map',
            filter: ['==', ['geometry-type'], 'Polygon'],
            paint: {
                'fill-color': 'rgba(0, 100, 0, 0.3)',
                'fill-outline-color': '#006400'
            }
        }
    ]
};
```

### 4.2 自动适配逻辑

```javascript
// 数据边界
const dataBounds = [
    [117.129648, 31.829566], // 西南角
    [117.145037, 31.846805]  // 东北角
];

// 地图初始化
const map = new maplibregl.Map({
    container: 'map',
    style: mapStyle,
    center: [117.138977, 31.833233], // 数据中心点
    zoom: 13 // 保守的初始缩放级别
});

// 加载完成后自动适配
map.on('load', function() {
    setTimeout(() => {
        map.fitBounds(dataBounds, {
            padding: 100,
            animate: true,
            duration: 2000,
            maxZoom: 15 // 限制最大缩放级别
        });
    }, 500);
});
```

### 4.3 图层控制实现

```javascript
// 图层可见性控制
function toggleLayer(layerId, visible) {
    const visibility = visible ? 'visible' : 'none';
    map.setLayoutProperty(layerId, 'visibility', visibility);
}

// 事件绑定
document.getElementById('lane-lines-toggle').addEventListener('change', function(e) {
    toggleLayer('lane-lines', e.target.checked);
});

document.getElementById('lane-polygons-toggle').addEventListener('change', function(e) {
    toggleLayer('lane-polygons', e.target.checked);
});
```

## 5. 性能优化

### 5.1 瓦片缓存策略

#### 浏览器缓存
```javascript
// 设置瓦片缓存头
map.on('sourcedata', function(e) {
    if (e.sourceId === 'hefei-map' && e.isSourceLoaded) {
        // 瓦片已缓存到浏览器
        console.log('Tiles cached');
    }
});
```

#### 服务端缓存
```python
def send_tile_response(self, tile_data):
    self.send_response(200)
    self.send_header('Content-Type', 'application/x-protobuf')
    self.send_header('Content-Length', len(tile_data))
    self.send_header('Cache-Control', 'max-age=86400')  # 24小时缓存
    if tile_data[:2] == b'\x1f\x8b':
        self.send_header('Content-Encoding', 'gzip')
    self.end_headers()
    self.wfile.write(tile_data)
```

### 5.2 数据压缩

#### MBTiles压缩
- **Protocol Buffers**: 高效的二进制格式
- **gzip压缩**: 减少传输大小
- **几何简化**: 不同缩放级别的细节层次

#### 传输优化
```javascript
// 启用瓦片压缩
const source = {
    type: 'vector',
    tiles: ['http://localhost:8000/hefei_map.mbtiles/{z}/{x}/{y}.pbf'],
    maxzoom: 16,
    minzoom: 0,
    scheme: 'xyz' // 标准瓦片方案
};
```

### 5.3 渲染性能

#### 样式优化
```javascript
// 使用表达式减少重绘
'line-color': [
    'case',
    ['==', ['get', 'lineColor'], 'YELLOW'], '#FFD700',
    '#1E90FF'
],

// 缩放相关的线宽
'line-width': [
    'interpolate', ['linear'], ['zoom'],
    10, 1,  // 10级时线宽1像素
    16, 4   // 16级时线宽4像素
]
```

## 6. 调试和监控

### 6.1 日志系统

```python
import logging

# 配置日志
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(name)s - %(levelname)s - %(message)s'
)

logger = logging.getLogger(__name__)

# 记录瓦片请求
def log_tile_request(self, z, x, y, status):
    logger.info(f"Tile request: Z{z}/X{x}/Y{y} - {status}")
```

### 6.2 性能监控

```javascript
// 监控地图事件
map.on('sourcedata', function(e) {
    if (e.isSourceLoaded) {
        console.log(`Source ${e.sourceId} loaded`);
    }
});

map.on('data', function(e) {
    if (e.dataType === 'source' && e.sourceDataType === 'metadata') {
        console.log('Source metadata loaded');
    }
});

// 监控渲染性能
map.on('render', function() {
    console.log('Map rendered');
});
```

### 6.3 错误处理

```javascript
// 全局错误处理
map.on('error', function(e) {
    console.error('Map error:', e);
    
    // 用户友好的错误提示
    if (e.error && e.error.status === 404) {
## 7. 地图可视化规范实现

根据地图可视化规范要求，实现以下功能：

### 7.1 车道线颜色区分实现

```javascript
// 按照规范要求，白色车道线改为深天蓝色以提高可见性
const laneLineColors = {
    'YELLOW': '#FFD700',           // 黄色车道线
    'YELLOW WHITE': '#FFD700',     // 黄白线处理为黄色
    'WHITE': '#1E90FF'             // 白色车道线改为深天蓝色
};

// MapLibre GL JS 样式配置
const lineColorExpression = [
    'case',
    ['==', ['get', 'lineColor'], 'YELLOW'], laneLineColors.YELLOW,
    ['==', ['get', 'lineColor'], 'YELLOW WHITE'], laneLineColors['YELLOW WHITE'],
    laneLineColors.WHITE  // 默认为白色线（蓝色显示）
];
```

### 7.2 图层控制功能

```javascript
// 图层可见性控制
class LayerController {
    constructor(map) {
        this.map = map;
        this.layers = {
            'lane-lines': true,
            'lane-polygons': true,
            'osm-layer': true
        };
    }
    
    toggleLayer(layerId) {
        const visibility = this.layers[layerId] ? 'none' : 'visible';
        this.map.setLayoutProperty(layerId, 'visibility', visibility);
        this.layers[layerId] = !this.layers[layerId];
    }
    
    // 创建控制面板
    createControlPanel() {
        const controlPanel = document.createElement('div');
        controlPanel.className = 'layer-control-panel';
        
        Object.keys(this.layers).forEach(layerId => {
            const checkbox = document.createElement('input');
            checkbox.type = 'checkbox';
            checkbox.checked = this.layers[layerId];
            checkbox.addEventListener('change', () => this.toggleLayer(layerId));
            
            const label = document.createElement('label');
            label.textContent = this.getLayerName(layerId);
            label.prepend(checkbox);
            
            controlPanel.appendChild(label);
        });
        
        return controlPanel;
    }
    
    getLayerName(layerId) {
        const names = {
            'lane-lines': '车道线',
            'lane-polygons': '车道面', 
            'osm-layer': '底图'
        };
        return names[layerId] || layerId;
    }
}
```

### 7.3 数据边界显示

```javascript
// 数据边界显示功能
function addDataBoundary(map) {
    const boundarySource = {
        'type': 'geojson',
        'data': {
            'type': 'Feature',
            'geometry': {
                'type': 'Polygon',
                'coordinates': [[
                    [117.129648, 31.829566], // 西南角
                    [117.145037, 31.829566], // 东南角
                    [117.145037, 31.846805], // 东北角
                    [117.129648, 31.846805], // 西北角
                    [117.129648, 31.829566]  // 闭合
                ]]
            }
        }
    };
    
    map.addSource('data-boundary', boundarySource);
    
    map.addLayer({
        'id': 'data-boundary-line',
        'type': 'line',
        'source': 'data-boundary',
        'paint': {
            'line-color': '#FF0000',
            'line-width': 2,
            'line-dasharray': [2, 2]
        }
    });
    
    map.addLayer({
        'id': 'data-boundary-fill',
        'type': 'fill',
        'source': 'data-boundary',
        'paint': {
            'fill-color': 'rgba(255, 0, 0, 0.1)'
        }
    });
}
```

### 7.4 全屏查看模式

```javascript
// 全屏功能实现
class FullscreenControl {
    constructor() {
        this.isFullscreen = false;
    }
    
    onAdd(map) {
        this.map = map;
        this.container = document.createElement('div');
        this.container.className = 'maplibregl-ctrl maplibregl-ctrl-group';
        
        const button = document.createElement('button');
        button.className = 'maplibregl-ctrl-fullscreen';
        button.type = 'button';
        button.title = '全屏';
        button.innerHTML = '⛶';
        
        button.addEventListener('click', () => this.toggleFullscreen());
        
        this.container.appendChild(button);
        return this.container;
    }
    
    toggleFullscreen() {
        if (!this.isFullscreen) {
            if (this.map.getContainer().requestFullscreen) {
                this.map.getContainer().requestFullscreen();
            }
        } else {
            if (document.exitFullscreen) {
                document.exitFullscreen();
            }
        }
        this.isFullscreen = !this.isFullscreen;
    }
}

// 添加全屏控件
map.addControl(new FullscreenControl(), 'top-right');
```

### 7.5 缩放和平移功能

地图缩放和平移功能由MapLibre GL JS自动提供，但可以进行个性化配置：

```javascript
// 地图交互配置
const map = new maplibregl.Map({
    container: 'map',
    style: mapStyle,
    center: [117.138977, 31.833233],
    zoom: 13,
    minZoom: 10,  // 最小缩放级别
    maxZoom: 16,  // 最大缩放级别
    dragPan: true,     // 允许拖拽平移
    scrollZoom: true,  // 允许滚轮缩放
    touchZoomRotate: true, // 允许触摸缩放旋转
    doubleClickZoom: true  // 允许双击缩放
});

// 缩放控件
map.addControl(new maplibregl.NavigationControl(), 'top-left');

// 比例尺控件
map.addControl(new maplibregl.ScaleControl({
    maxWidth: 100,
    unit: 'metric'
}));
```
    }
});

// 网络错误处理
map.on('sourcedata', function(e) {
    if (e.isSourceLoaded === false && e.sourceDataType === 'tiles') {
        console.warn('Failed to load some tiles');
    }
});
```

## 7. 部署和维护

### 7.1 生产环境配置

#### Nginx代理配置
```nginx
server {
    listen 80;
    server_name hefei-map.example.com;
    
    location / {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    location ~* \.(pbf|json)$ {
        proxy_pass http://localhost:8000;
        proxy_cache_valid 200 24h;
        add_header Cache-Control "public, max-age=86400";
    }
}
```

#### Docker容器化
```dockerfile
FROM python:3.9-slim

WORKDIR /app
COPY . /app

RUN pip install -r requirements.txt

EXPOSE 8000

CMD ["python", "serve_map.py"]
```

### 7.2 监控指标

| 指标 | 说明 | 阈值 |
|-----|------|------|
| 瓦片请求成功率 | 成功请求/总请求 | >95% |
| 平均响应时间 | 瓦片请求响应时间 | <200ms |
| 内存使用率 | 服务器内存占用 | <80% |
| 磁盘使用率 | MBTiles文件大小 | 监控增长 |

### 7.3 数据更新流程

1. **数据验证**: 新数据格式和范围检查
2. **增量更新**: 识别变更的区域
3. **重新生成**: 更新MBTiles文件
4. **热更新**: 无停机更新服务
5. **版本管理**: 保留历史版本备份

---

*本文档涵盖了高精地图数据处理的完整技术实现，包括数据处理、瓦片生成、服务部署和前端展示的所有关键环节。*