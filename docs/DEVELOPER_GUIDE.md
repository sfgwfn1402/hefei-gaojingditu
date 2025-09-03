# 开发者指南

## 项目架构

### 技术栈
- **后端**: Python 3.8+ (HTTP服务器，数据处理)
- **前端**: HTML5, JavaScript (MapLibre GL JS, Mapbox GL JS)
- **数据处理**: tippecanoe (矢量瓦片生成)
- **数据格式**: GeoJSON, MBTiles, JSON

### 架构模式
```
数据层 → 处理层 → 服务层 → 展示层
```

1. **数据层**: 原始JSON文件 (`data/raw/`)
2. **处理层**: Python脚本处理和转换 (`scripts/`)
3. **服务层**: HTTP服务器提供瓦片服务 (`scripts/serve_map.py`)
4. **展示层**: Web地图查看器 (`web/`)

## 核心组件

### 数据处理模块

#### merge_json_to_mbtiles.py
```python
# 主要功能
- 读取原始JSON文件
- 合并为统一GeoJSON格式
- 数据验证和清理
- 生成中间处理文件

# 关键函数
read_geojson_files()     # 读取文件
merge_geojson_features() # 合并数据
save_merged_geojson()    # 保存结果
```

#### convert_to_mbtiles.sh
```bash
# 主要功能
- 使用tippecanoe生成瓦片
- 优化瓦片参数
- 错误处理和备份
- 自动化处理流程

# 关键参数
-zg                      # 自动缩放级别
--drop-densest-as-needed # 密集区域优化
--extend-zooms-if-still-dropping # 扩展缩放
```

### 服务端模块

#### serve_map.py
```python
# 核心特性
- HTTP静态文件服务
- MBTiles瓦片接口
- CORS跨域支持
- TMS坐标转换
- 错误处理机制

# 关键接口
GET /                           # 静态文件
GET /hefei_map.mbtiles/{z}/{x}/{y}.pbf  # 瓦片接口
OPTIONS *                       # CORS预检
```

### 前端模块

#### 地图查看器特性
```javascript
// 核心功能
- MapLibre GL JS / Mapbox GL JS 地图渲染
- 矢量瓦片数据加载
- 交互控件 (缩放、全屏、导航)
- 自动数据边界适配
- 样式配置和图层控制

// 样式配置
车道线颜色映射
缩放级别适配
图层显示控制
```

## 开发环境设置

### 本地开发
```bash
# 1. 克隆项目
git clone <repo>
cd hefei-gaojingditu

# 2. 设置权限
chmod +x *.sh scripts/*.sh

# 3. 安装依赖
brew install tippecanoe  # macOS
# 或 apt-get install tippecanoe  # Ubuntu

# 4. 处理数据
./process-data.sh

# 5. 启动开发服务器
npm run dev
# 或
python3 scripts/serve_map.py
```

### 开发工作流
```bash
# 数据修改后
npm run process-data

# 快速重启服务
npm run dev

# 检查数据状态
npm run check-data

# 测试服务
npm run test
```

## API参考

### 瓦片服务API

#### 获取瓦片
```
GET /hefei_map.mbtiles/{z}/{x}/{y}.pbf

参数:
- z: 缩放级别 (0-16)
- x: 瓦片列号
- y: 瓦片行号

响应:
- Content-Type: application/x-protobuf
- Content-Encoding: gzip (如果压缩)
```

#### 示例请求
```bash
curl http://localhost:8000/hefei_map.mbtiles/13/6761/4860.pbf
```

### 静态文件API

#### Web资源
```
GET /web/{filename}

支持文件:
- map_viewer.html  # 功能版
- view_map.html    # 简洁版  
- test_map.html    # 测试版
```

## 数据格式规范

### 输入数据格式
```json
{
  "type": "FeatureCollection",
  "features": [
    {
      "type": "Feature", 
      "properties": {
        "id": "unique_id",
        "lineColor": "WHITE|YELLOW|YELLOW WHITE",
        "lineType": "SOLID|BROKEN|DOUBLE BROKEN|BROKEN SOLID"
      },
      "geometry": {
        "type": "LineString|Polygon",
        "coordinates": [[lon, lat], ...]
      }
    }
  ]
}
```

### MBTiles输出规范
```sql
-- metadata表
name: HeFei Vector Map
type: overlay  
version: 1.0
format: pbf
bounds: 117.129648,31.829566,117.145037,31.846805

-- tiles表  
zoom_level: 0-16
tile_column: x坐标
tile_row: y坐标 (TMS格式)
tile_data: Protocol Buffer数据
```

## 样式配置

### 车道线样式
```javascript
// 颜色映射
const lineColors = {
  'YELLOW': '#FFD700',        // 黄色
  'YELLOW WHITE': '#FFD700',  // 黄白线
  'WHITE': '#1E90FF'          // 白色改为蓝色(提高可见性)
};

// 宽度映射
const lineWidth = [
  'interpolate', ['linear'], ['zoom'],
  10, 1,   // 缩放级别10时宽度1px
  16, 3    // 缩放级别16时宽度3px
];
```

### 图层配置
```javascript
// 图层顺序 (从下到上)
1. OSM底图层
2. 车道面层 (fill)
3. 车道线层 (line)  
4. 标注层 (symbol)
```

## 性能优化

### 数据处理优化
```bash
# tippecanoe参数调优
--drop-densest-as-needed    # 自动简化密集区域
--extend-zooms-if-still-dropping  # 扩展缩放级别
-zg                         # 自动选择最优缩放范围
```

### 服务端优化
```python
# HTTP缓存
self.send_header('Cache-Control', 'public, max-age=86400')

# Gzip压缩
if tile_data[:2] == b'\x1f\x8b':
    self.send_header('Content-Encoding', 'gzip')
```

### 前端优化  
```javascript
// 懒加载瓦片
maxzoom: 16,
minzoom: 0

// 自动适配边界
map.fitBounds(bounds, {maxZoom: 15})
```

## 测试和调试

### 单元测试
```bash
# 测试数据处理
python3 -m pytest tests/test_data_processing.py

# 测试服务器
curl -f http://localhost:8000/web/view_map.html
```

### 调试技巧
```javascript
// 浏览器调试
console.log('地图加载完成');
map.on('error', console.error);

// 网络调试
// 检查开发者工具的Network面板
// 查看瓦片请求状态
```

### 日志分析
```python
# 服务器日志
print(f"Tile request: z={z}, x={x}, y={y}")
print(f"TMS conversion: y={y} -> tms_y={tms_y}")
```

## 部署和运维

### Docker部署
```dockerfile
FROM python:3.9-slim
RUN apt-get update && apt-get install -y tippecanoe
WORKDIR /app
COPY . .
RUN chmod +x *.sh scripts/*.sh
EXPOSE 8000
CMD ["./start.sh"]
```

### 生产环境配置
```bash
# 使用Gunicorn
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:8000 scripts.serve_map:app

# 使用Nginx反向代理  
location / {
    proxy_pass http://localhost:8000;
}
```

### 监控和维护
```bash
# 健康检查
curl -f http://localhost:8000/web/view_map.html

# 性能监控  
htop
iotop
nethogs

# 日志轮转
logrotate /etc/logrotate.d/hefei-map
```

## 扩展开发

### 添加新数据源
1. 修改 `scripts/merge_json_to_mbtiles.py`
2. 添加新的文件读取逻辑
3. 更新数据合并函数
4. 重新生成瓦片

### 自定义样式主题
1. 编辑地图样式JSON
2. 修改颜色和符号配置
3. 添加新的图层类型
4. 更新图例说明

### 集成外部服务
```javascript
// 添加新的瓦片源
sources: {
  'external-tiles': {
    type: 'vector',
    url: 'mapbox://external.tileset'
  }
}
```

---

更多技术细节请参考项目源码和注释。