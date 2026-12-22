"""The settings in `bridge.toml`, with the paths made absolute against the clone."""

from __future__ import annotations

import tomllib
from dataclasses import dataclass
from pathlib import Path

PACKAGE = Path(__file__).resolve().parents[2]
CLONE = PACKAGE.parents[1]


@dataclass(frozen=True)
class Config:
    port: int
    wait_seconds: float
    executable: Path
    user_folder: Path
    options: dict[str, str]


def load(path: Path = PACKAGE / "bridge.toml") -> Config:
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    return Config(
        port=data["port"],
        wait_seconds=data["wait_seconds"],
        executable=CLONE / data["executable"],
        user_folder=CLONE / data["user_folder"],
        options=dict(data["options"]),
    )
