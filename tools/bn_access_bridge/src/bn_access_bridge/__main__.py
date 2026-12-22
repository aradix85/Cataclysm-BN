"""Entry point for Claude Code: `python -m bn_access_bridge`, as `.mcp.json` starts it."""

from bn_access_bridge.config import load
from bn_access_bridge.server import build


def main() -> None:
    build(load()).run("stdio")


if __name__ == "__main__":
    main()
