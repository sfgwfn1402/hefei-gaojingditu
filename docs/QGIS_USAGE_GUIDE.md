# QGIS 中使用 MBTiles 文件指南

## 📋 文件信息

**QGIS 兼容版本**: `/Users/duwei/workspace/wanji/hefei-gaojingditu/data/processed/hefei_map_qgis.mbtiles`

### 文件特性

- **格式**: MBTiles (矢量瓦片)
- **缩放级别**: 8-16 级
- **数据范围**: 117.129643,31.829564,117.145039,31.846806
- **图层名称**: hefei_map
- **要素数量**: 1,255 个 (主要为车道线)
- **属性字段**:
  - `id`: 要素唯一标识
  - `lineColor`: 线颜色 (WHITE, YELLOW, YELLOW WHITE)
  - `lineType`: 线类型 (SOLID, BROKEN, DOUBLE BROKEN, BROKEN SOLID)

## 🗺️ QGIS 中加载 MBTiles

### 方法 1: 拖拽加载（推荐）

1. 打开 QGIS Desktop
2. 直接拖拽 `hefei_map_qgis.mbtiles` 文件到 QGIS 主窗口
3. QGIS 会自动识别并加载矢量瓦片图层

### 方法 2: 通过菜单加载

1. 打开 QGIS Desktop
2. 点击 **图层** → **添加图层** → **添加矢量瓦片图层**
3. 在对话框中：
   - 选择 **文件** 作为源类型
   - 浏览选择 `hefei_map_qgis.mbtiles` 文件
   - 点击 **添加**

### 方法 3: 数据源管理器

1. 点击 **数据源管理器** 图标 (或按 Ctrl+L)
2. 选择左侧的 **矢量瓦片** 选项卡
3. 点击 **新建** 按钮
4. 选择文件并添加

## 🎨 样式配置建议

### 车道线样式配置

在 QGIS 中可以根据属性配置不同样式：

#### 按线颜色分类

```sql
-- 创建基于lineColor的分类样式
CASE
  WHEN "lineColor" = 'YELLOW' THEN '黄色车道线'
  WHEN "lineColor" = 'YELLOW WHITE' THEN '黄白车道线'
  WHEN "lineColor" = 'WHITE' THEN '白色车道线'
  ELSE '其他'
END
```

#### 按线类型分类

```sql
-- 创建基于lineType的分类样式
CASE
  WHEN "lineType" = 'SOLID' THEN '实线'
  WHEN "lineType" = 'BROKEN' THEN '虚线'
  WHEN "lineType" = 'DOUBLE BROKEN' THEN '双虚线'
  WHEN "lineType" = 'BROKEN SOLID' THEN '虚实线'
  ELSE '其他'
END
```

### 建议配色方案

- **黄色线**: RGB(255, 215, 0) - #FFD700
- **白色线**: RGB(30, 144, 255) - #1E90FF (深天蓝，便于在白色背景上显示)
- **线宽**: 根据缩放级别动态调整，建议 1-3 像素

## 🔍 使用技巧

### 1. 缩放级别

- **最佳显示**: 13-15 级
- **最小缩放**: 8 级（数据开始可见）
- **最大缩放**: 16 级（最高精度）

### 2. 查看属性

- 使用 **识别要素** 工具查看车道线属性
- 可以看到 lineColor 和 lineType 等属性信息

### 3. 过滤数据

使用 QGIS 的过滤功能：

```sql
-- 只显示黄色实线
"lineColor" = 'YELLOW' AND "lineType" = 'SOLID'

-- 只显示虚线类型
"lineType" IN ('BROKEN', 'DOUBLE BROKEN', 'BROKEN SOLID')
```

### 4. 空间查询

- 可以与其他图层进行空间关系查询
- 支持缓冲区分析、交集分析等

## ⚠️ 注意事项

1. **坐标系**: 数据使用 WGS84 坐标系 (EPSG:4326)
2. **数据范围**: 仅覆盖合肥市部分区域
3. **缩放限制**: 超出 8-16 级缩放范围可能无数据显示
4. **性能**: 矢量瓦片在高缩放级别下性能良好

## 🔧 故障排除

### 问题: QGIS 无法加载 MBTiles

**解决方法**:

1. 确认 QGIS 版本支持矢量瓦片（3.14+推荐）
2. 检查文件路径是否正确
3. 确认文件未被其他程序占用

### 问题: 地图显示空白

**解决方法**:

1. 检查当前视图范围是否在数据边界内
2. 调整缩放级别到 8-16 级范围
3. 使用"缩放到图层"功能

### 问题: 样式显示异常

**解决方法**:

1. 检查属性字段名称是否正确
2. 确认表达式语法正确
3. 使用简单样式先测试基本显示

## 📞 技术支持

如果遇到问题，请检查：

1. MBTiles 文件完整性
2. QGIS 版本兼容性
3. 数据范围和缩放级别设置

---

**生成时间**: $(date)
**文件版本**: 1.0.0
**数据来源**: 合肥车路云项目
