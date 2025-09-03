# 合肥高精地图数据可视化系统 - Python路径配置

import sys
import os
from typing import Final

# 添加项目根目录到Python路径
project_root: str = os.path.dirname(os.path.abspath(__file__))
if project_root not in sys.path:
    sys.path.insert(0, project_root)

# 添加scripts目录到Python路径  
scripts_dir: str = os.path.join(project_root, 'scripts')
if scripts_dir not in sys.path:
    sys.path.insert(0, scripts_dir)

# 导出常用路径变量
DATA_RAW_DIR: Final[str] = os.path.join(project_root, 'data', 'raw')
DATA_PROCESSED_DIR: Final[str] = os.path.join(project_root, 'data', 'processed')
SCRIPTS_DIR: Final[str] = scripts_dir
WEB_DIR: Final[str] = os.path.join(project_root, 'web')
DOCS_DIR: Final[str] = os.path.join(project_root, 'docs')

# 项目配置
PROJECT_NAME: Final[str] = "hefei-gaojingditu"
PROJECT_VERSION: Final[str] = "1.0.0"
PYTHON_VERSION: Final[str] = "3.8+"