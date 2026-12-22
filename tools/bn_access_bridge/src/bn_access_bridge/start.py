"""Starts the game for the bridge: `python -m bn_access_bridge.start`.

Run it through radix_process with outside=true, so that the game survives an update of the
Claude app (the global working document). It prepares the bridge's own user folder, turns
the bridge on, hides the window, and waits until the game stops.
"""

from __future__ import annotations

import json
import os
import subprocess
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


def main() -> None:
    config = load()
    write_options(config)
    environment = {
        **os.environ,
        "BN_ACCESS_BRIDGE": str(config.port),
        # A window that is never shown never takes the owner's focus.
        "SDL_VIDEO_DRIVER": "offscreen",
    }
    # The game finds its data only from the clone, and wants the folder with a separator.
    command = [str(config.executable), "--userdir", f"{config.user_folder}{os.sep}"]
    raise SystemExit(subprocess.run(command, cwd=CLONE, env=environment).returncode)


if __name__ == "__main__":
    main()
