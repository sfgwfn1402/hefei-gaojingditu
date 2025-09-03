# Type stubs for scripts module

from typing import Any, Dict, List, Optional, Union, Final
from pathlib import Path

# merge_json_to_geojson module types
GeoJSONFeature = Dict[str, Any]
GeoJSONCollection = Dict[str, Any]
FeatureList = List[GeoJSONFeature]
Statistics = Dict[str, Union[int, Dict[str, int]]]

# serve_map module types
class CustomHandler:
    def __init__(self, *args: Any, **kwargs: Any) -> None: ...
    def end_headers(self) -> None: ...
    def do_OPTIONS(self) -> None: ...
    def do_GET(self) -> None: ...

def get_project_root() -> str: ...
def main() -> None: ...

# Constants
PORT: Final[int]
project_root: str
current_dir: str