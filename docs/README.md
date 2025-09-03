# 📚 文档导航

欢迎使用合肥高精地图数据可视化系统！本项目提供了从高精地图JSON源数据到Web地图可视化的完整解决方案。

## 📖 文档体系

### 🎯 快速入门
- **[README.md](../README.md)** - 项目概述、系统架构、部署指南
- **[QUICK_START.md](./QUICK_START.md)** - 5分钟快速开始指南
- **[INSTALL.md](../INSTALL.md)** - 详细安装和部署指南

### 🔧 技术文档
- **[TECHNICAL_GUIDE.md](./TECHNICAL_GUIDE.md)** - 技术实现细节和规范
- **[DEVELOPER_GUIDE.md](./DEVELOPER_GUIDE.md)** - 开发者指南和API参考

### 📋 项目管理
- **[PROJECT_GUIDE.md](./PROJECT_GUIDE.md)** - 项目使用指南和配置说明

## 🚀 推荐阅读顺序

### 👨‍💻 开发者路径
1. **[README.md](../README.md)** - 了解项目整体架构
2. **[QUICK_START.md](./QUICK_START.md)** - 快速启动项目
3. **[TECHNICAL_GUIDE.md](./TECHNICAL_GUIDE.md)** - 深入技术细节
4. **[DEVELOPER_GUIDE.md](./DEVELOPER_GUIDE.md)** - 开发和扩展

### 🏃‍♂️ 用户路径
1. **[QUICK_START.md](./QUICK_START.md)** - 5分钟上手
2. **[PROJECT_GUIDE.md](./PROJECT_GUIDE.md)** - 详细使用说明
3. **[README.md](../README.md)** - 完整功能介绍

### 🚀 部署路径
1. **[INSTALL.md](../INSTALL.md)** - 环境准备和安装
2. **[README.md](../README.md)** - 部署配置和生产优化
3. **[TECHNICAL_GUIDE.md](./TECHNICAL_GUIDE.md)** - 故障排除和性能调优

## 🎯 文档特色

### 📋 完整性
- ✅ **项目概述** - 系统架构、技术选型、数据流程
- ✅ **快速开始** - 5分钟启动、常用命令、故障排除
- ✅ **技术细节** - 数据处理、瓦片生成、前端配置
- ✅ **部署指南** - 开发环境、生产部署、Docker容器
- ✅ **开发文档** - API参考、扩展开发、性能优化

### 🔍 实用性
- 🎯 **步骤清晰** - 每个操作都有明确的命令和预期结果
- 💡 **示例丰富** - 大量代码示例和配置文件模板
- 🚨 **问题解决** - 常见问题和解决方案汇总
- 📊 **图表说明** - 架构图、流程图、数据统计

### 🔄 维护性
- 📅 **版本控制** - 文档版本与代码同步更新
- 🔍 **内容索引** - 清晰的文档导航和交叉引用
- 💬 **反馈机制** - 支持用户反馈和文档改进
- 🔄 **持续更新** - 根据用户需求不断完善

## 📞 技术支持

### 🐛 问题反馈
如果在使用过程中遇到问题，请按以下顺序查找解决方案：

1. **[QUICK_START.md](./QUICK_START.md) - 常见问题部分**
2. **[TECHNICAL_GUIDE.md](./TECHNICAL_GUIDE.md) - 调试和监控部分**
3. **检查服务器日志** - 查看控制台输出和错误信息
4. **验证环境配置** - 确认Python版本、tippecanoe安装等

### 🔧 自助诊断
```bash
# 检查项目状态
npm run check-data     # 数据完整性检查
npm run test          # 服务可用性测试
./start.sh            # 重新启动服务

# 查看系统信息
python3 --version     # Python版本
tippecanoe --version  # Tippecanoe版本
ls -la data/processed/ # 数据文件状态
```

### 📧 联系方式
- **项目地址**: /Users/duwei/workspace/wanji/hefei-gaojingditu
- **技术栈**: Python + tippecanoe + MapLibre GL JS
- **数据格式**: GeoJSON → MBTiles → Web地图

---

## 🎉 开始使用

现在你已经了解了完整的文档体系！建议从 **[QUICK_START.md](./QUICK_START.md)** 开始，5分钟内即可看到合肥高精地图的可视化效果。

**祝你使用愉快！** 🚀