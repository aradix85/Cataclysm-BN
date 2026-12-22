"""Starts the game for the bridge: `python -m bn_access_bridge.start [game options]`.

Run it through radix_process with outside=true, so that the game survives an update of the
Claude app (the global working document). It prepares the bridge's own user folder, turns
the bridge on with the screen reader silent, hides the window, and waits until the game
stops. Options after it go to the game, such as `--world NAME`, `--record DIR` or
`--replay DIR`.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
from pathlib import Path

from bn_access_bridge.config import CLONE, Config, load

FIRST_RUN_OPTIONS = CLONE / "build-data" / "bn-access" / "options.json"


def write_options(config: Config) -> Path:
    """The first-run settings plus the bridge's own, without a byte order mark."""
    options = [
        entry
        for entry in json.loads(FIRST_RUN_OPTIONS.read_text(encoding="utf-8"))
        if entry["name"] not in config.options
    ]
    options += [{"name": name, "value": value} for name, value in config.options.items()]
    path = config.user_folder / "config" / "options.json"
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(options, indent=2), encoding="utf-8")
    return path


def command(config: Config, game_options: list[str]) -> list[str]:
    """The game with its own user folder, which it wants with a separator at the end."""
    return [
        str(config.executable),
        "--userdir",
        f"{config.user_folder}{os.sep}",
        *game_options,
    ]


def main() -> None:
    config = load()
    write_options(config)
    environment = {
        **os.environ,
        "BN_ACCESS_BRIDGE": str(config.port),
        # A trial: what the layer says goes to the session, not to the owner's NVDA.
        "BN_ACCESS_BRIDGE_SILENT": "1",
        # A window that is never shown never takes the owner's focus.
        "SDL_VIDEO_DRIVER": "offscreen",
    }
    # The game finds its data only from the clone.
    run = subprocess.run(command(config, sys.argv[1:]), cwd=CLONE, env=environment)
    raise SystemExit(run.returncode)


if __name__ == "__main__":
    main()
