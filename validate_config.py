#!/usr/bin/env python3
"""验证开发环境配置和IDE支持"""

import os
import sys
import json
from pathlib import Path
from typing import Dict, List, Any

def check_vscode_config() -> Dict[str, Any]:
    """检查VSCode配置"""
    config_path = Path(".vscode/settings.json")
    if not config_path.exists():
        return {"status": "missing", "message": "VSCode配置文件不存在"}
    
    try:
        with open(config_path, 'r', encoding='utf-8') as f:
            config = json.load(f)
        
        # 检查关键配置
        required_keys = [
            "python.defaultInterpreterPath",
            "python.analysis.typeCheckingMode",
            "python.languageServer"
        ]
        
        missing_keys = [key for key in required_keys if key not in config]
        if missing_keys:
            return {
                "status": "incomplete", 
                "message": f"缺少配置: {missing_keys}",
                "config": config
            }
        
        return {"status": "ok", "message": "VSCode配置正常", "config": config}
        
    except Exception as e:
        return {"status": "error", "message": f"配置文件错误: {e}"}

def check_python_environment() -> Dict[str, Any]:
    """检查Python环境"""
    result = {
        "python_version": f"{sys.version_info.major}.{sys.version_info.minor}.{sys.version_info.micro}",
        "executable": sys.executable,
        "path": sys.path[:3],  # 显示前3个路径
    }
    
    # 检查关键包
    packages_to_check = ["mypy", "black", "flake8", "pylint"]
    installed_packages = {}
    
    for package in packages_to_check:
        try:
            __import__(package)
            installed_packages[package] = "✅ 已安装"
        except ImportError:
            installed_packages[package] = "❌ 未安装"
    
    result["packages"] = installed_packages
    return result

def check_project_structure() -> Dict[str, Any]:
    """检查项目结构"""
    required_files = [
        "__init__.py",
        "scripts/__init__.py",
        "py.typed",
        "mypy.ini",
        ".pylintrc",
        "typings/__init__.py",
        ".vscode/settings.json",
        ".vscode/extensions.json"
    ]
    
    file_status = {}
    for file_path in required_files:
        path = Path(file_path)
        if path.exists():
            file_status[file_path] = "✅ 存在"
        else:
            file_status[file_path] = "❌ 缺失"
    
    return file_status

def check_imports() -> Dict[str, Any]:
    """测试导入功能"""
    import_tests = {}
    
    # 测试标准库导入
    try:
        import json, os, sys
        import_tests["标准库"] = "✅ 正常"
    except Exception as e:
        import_tests["标准库"] = f"❌ 错误: {e}"
    
    # 测试项目模块导入
    try:
        import scripts
        from scripts import merge_json_to_geojson, serve_map
        import_tests["项目模块"] = "✅ 正常"
    except Exception as e:
        import_tests["项目模块"] = f"❌ 错误: {e}"
    
    # 测试类型注解
    try:
        from typing import Dict, List, Any, Optional, Union, Final
        import_tests["类型注解"] = "✅ 正常"
    except Exception as e:
        import_tests["类型注解"] = f"❌ 错误: {e}"
    
    return import_tests

def main() -> None:
    """主函数"""
    print("=" * 60)
    print("          Python IDE 配置验证")
    print("=" * 60)
    
    # 1. VSCode配置检查
    print("\n🔧 VSCode配置检查:")
    vscode_config = check_vscode_config()
    print(f"   状态: {vscode_config['status']}")
    print(f"   信息: {vscode_config['message']}")
    
    # 2. Python环境检查
    print("\n🐍 Python环境检查:")
    py_env = check_python_environment()
    print(f"   版本: {py_env['python_version']}")
    print(f"   路径: {py_env['executable']}")
    print("   开发包:")
    for package, status in py_env['packages'].items():
        print(f"     {package}: {status}")
    
    # 3. 项目结构检查
    print("\n📁 项目结构检查:")
    structure = check_project_structure()
    for file_path, status in structure.items():
        print(f"   {file_path}: {status}")
    
    # 4. 导入测试
    print("\n📥 导入功能测试:")
    imports = check_imports()
    for test_name, status in imports.items():
        print(f"   {test_name}: {status}")
    
    # 5. 总结和建议
    print("\n" + "=" * 60)
    print("🎯 配置建议:")
    
    if vscode_config["status"] != "ok":
        print("   - 检查VSCode配置文件")
    
    missing_packages = [pkg for pkg, status in py_env['packages'].items() if "❌" in status]
    if missing_packages:
        print(f"   - 安装缺失的开发包: {', '.join(missing_packages)}")
    
    missing_files = [file for file, status in structure.items() if "❌" in status]
    if missing_files:
        print(f"   - 创建缺失的文件: {', '.join(missing_files)}")
    
    failed_imports = [test for test, status in imports.items() if "❌" in status]
    if failed_imports:
        print(f"   - 修复导入问题: {', '.join(failed_imports)}")
    
    print("\n💡 如果Python关键词仍无法跳转，请:")
    print("   1. 重启VS Code")
    print("   2. 选择正确的Python解释器 (.venv/bin/python)")  
    print("   3. 确保安装了Pylance扩展")
    print("   4. 检查工作区根目录设置")
    print("=" * 60)

if __name__ == "__main__":
    main()