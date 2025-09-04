# 安装部署指南

## 系统要求

- **操作系统**: macOS, Linux, Windows
- **Python**: 3.8+
- **磁盘空间**: 至少 500MB 可用空间
- **网络**: 需要访问 OpenStreetMap 瓦片服务

## 安装步骤

### 1. 克隆或下载项目

```bash
# 如果使用Git
git clone <项目地址>
cd hefei-gaojingditu

# 或者直接解压项目文件到目录
```

### 2. 安装依赖

#### Python 环境 (必需)

```bash
# 确认Python版本
python3 --version

# 如果版本低于3.8，请升级Python
```

#### Tippecanoe (推荐)

```bash
# macOS
brew install tippecanoe

# Ubuntu/Debian
sudo apt-get update
sudo apt-get install tippecanoe

# CentOS/RHEL
sudo yum install tippecanoe

# Windows (使用WSL或Docker)
# 请参考 https://github.com/mapbox/tippecanoe
```

### 3. 准备数据

确保以下数据文件存在：

```
data/raw/hd_cdx.json
data/raw/hd_cdm.json
```

### 4. 设置权限

```bash
chmod +x *.sh scripts/*.sh
```

## 首次运行

### 处理数据

```bash
./process-data.sh
```

这个脚本会：

1. 合并原始 JSON 文件
2. 生成 GeoJSON 格式
3. 转换为 MBTiles 瓦片格式

### 启动服务

```bash
./start.sh
```

### 验证安装

打开浏览器访问：

- http://localhost:8000/web/view_map.html

如果看到合肥地图数据，说明安装成功！

## 故障排除

### 问题 1: Python 版本不兼容

```bash
# 安装pyenv管理Python版本
curl https://pyenv.run | bash
pyenv install 3.9.0
pyenv global 3.9.0
```

### 问题 2: Tippecanoe 未安装

如果没有 tippecanoe，系统会使用预处理的瓦片文件。
但为了最佳体验，建议安装 tippecanoe。

### 问题 3: 端口 8000 被占用

```bash
# 查看占用进程
lsof -i :8000

# 杀死占用进程
kill -9 <PID>

# 或者修改端口
export PORT=8080
./start.sh
```

### 问题 4: 数据文件缺失

确保原始数据文件在正确位置：

```bash
ls -la data/raw/
# 应该看到：hd_cdx.json 和 hd_cdm.json
```

## 生产部署

### 使用 Nginx 代理

```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://localhost:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### 使用 Docker

```dockerfile
FROM python:3.9-slim

WORKDIR /app
COPY . .

RUN apt-get update && apt-get install -y tippecanoe
RUN chmod +x *.sh scripts/*.sh

EXPOSE 8000
CMD ["./start.sh"]
```

### 使用进程管理器

```bash
# 使用PM2
npm install -g pm2
pm2 start scripts/serve_map.py --name hefei-map

# 使用systemd
sudo cp deploy/hefei-map.service /etc/systemd/system/
sudo systemctl enable hefei-map
sudo systemctl start hefei-map
```

## 更新和维护

### 更新数据

1. 替换 `data/raw/` 中的文件
2. 运行 `./process-data.sh`
3. 重启服务

### 备份重要文件

定期备份：

- `data/` 目录
- 配置文件
- 自定义修改

### 监控服务

```bash
# 检查服务状态
curl -f http://localhost:8000/web/view_map.html || echo "Service down"

# 查看日志
tail -f /var/log/hefei-map.log
```

---

如有问题，请查看 `docs/PROJECT_GUIDE.md` 获取详细帮助。
