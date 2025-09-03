#!/bin/bash

# 开发环境设置脚本
# 用于配置IDE支持和代码跳转功能

set -e  # 遇到错误时停止执行

echo "========================================"
echo "      设置开发环境"
echo "========================================"

# 检查Python版本
echo "检查Python环境..."
python3 --version

# 创建虚拟环境（如果不存在）
if [ ! -d ".venv" ]; then
    echo "创建Python虚拟环境..."
    python3 -m venv .venv
    echo "✅ 虚拟环境已创建"
else
    echo "✅ 虚拟环境已存在"
fi

# 激活虚拟环境
echo "激活虚拟环境..."
source .venv/bin/activate

# 升级pip
echo "升级pip..."
python -m pip install --upgrade pip

# 安装开发依赖
echo "安装开发依赖..."
if [ -f "requirements-dev.txt" ]; then
    python -m pip install -r requirements-dev.txt
    echo "✅ 开发依赖安装完成"
else
    echo "❌ requirements-dev.txt 未找到"
fi

# 安装基础运行依赖
if [ -f "requirements.txt" ]; then
    echo "安装运行依赖..."
    python -m pip install -r requirements.txt
    echo "✅ 运行依赖安装完成"
fi

# 验证IDE配置
echo "验证IDE配置..."
if [ -d ".vscode" ]; then
    echo "✅ VSCode配置已存在"
else
    echo "⚠️  .vscode 目录未找到"
fi

if [ -f "__init__.py" ]; then
    echo "✅ 项目__init__.py已存在"
else
    echo "⚠️  项目__init__.py未找到"
fi

if [ -f "scripts/__init__.py" ]; then
    echo "✅ scripts模块__init__.py已存在"
else
    echo "⚠️  scripts模块__init__.py未找到"
fi

echo ""
echo "========================================"
echo "开发环境设置完成！"
echo ""
echo "🔧 可用的开发工具："
echo "   - black: 代码格式化"
echo "   - flake8: 代码风格检查"
echo "   - mypy: 类型检查"
echo "   - pylint: 代码质量检查"
echo "   - pytest: 单元测试"
echo ""
echo "💡 使用方法："
echo "   source .venv/bin/activate    # 激活虚拟环境"
echo "   mypy scripts/               # 类型检查"
echo "   black scripts/              # 代码格式化"
echo "   flake8 scripts/             # 代码风格检查"
echo "   pylint scripts/             # 代码质量检查"
echo ""
echo "🎯 VS Code配置已优化："
echo "   - 启用Pylance语言服务器"
echo "   - 严格类型检查模式"
echo "   - 自动导入补全"
echo "   - 代码跳转和智能提示"
echo "   - 格式化和保存时自动整理导入"
echo ""
echo "IDE代码跳转功能说明："
echo "1. 在VSCode中打开项目"
echo "2. 安装Python扩展和Pylance"
echo "3. 选择正确的Python解释器(.venv/bin/python)"
echo "4. 现在可以使用Ctrl+点击进行代码跳转"
echo ""
echo "如果仍然无法跳转，请检查："
echo "- Python扩展是否已安装"
echo "- 是否选择了正确的Python解释器"
echo "- 工作区是否在项目根目录"
echo "- 是否重启了VS Code以应用配置"
echo "========================================"