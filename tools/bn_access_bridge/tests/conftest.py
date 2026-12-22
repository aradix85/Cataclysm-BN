"""A stand-in for the game: it listens on a free port and answers as `access_bridge` does."""

from __future__ import annotations

import json
import socket
import threading
from collections.abc import Callable, Iterator
from pathlib import Path
from typing import Any

import pytest

from bn_access_bridge.config import Config

Answer = Callable[[dict[str, Any]], list[dict[str, Any]]]


class FakeGame:
    """Gives each request to `answer`, which returns the lines to send back."""

    def __init__(self) -> None:
        self.requests: list[dict[str, Any]] = []
        self.answer: Answer = lambda request: []
        self._listener = socket.create_server(("127.0.0.1", 0))
        self.port: int = self._listener.getsockname()[1]
        threading.Thread(target=self._serve, daemon=True).start()

    def _serve(self) -> None:
        while True:
            client, _ = self._listener.accept()
            with client, client.makefile("rwb") as stream:
                for line in stream:
                    request = json.loads(line)
                    self.requests.append(request)
                    for answer in self.answer(request):
                        stream.write(json.dumps(answer).encode() + b"\n")
                    stream.flush()


@pytest.fixture
def anyio_backend() -> str:
    return "asyncio"


@pytest.fixture
def game() -> FakeGame:
    return FakeGame()


@pytest.fixture
def config(game: FakeGame, tmp_path: Path) -> Iterator[Config]:
    yield Config(
        port=game.port,
        wait_seconds=0.5,
        executable=tmp_path / "game.exe",
        user_folder=tmp_path / "user",
        options={"SOUND_ENABLED": "false"},
    )


def free_port() -> int:
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        port: int = s.getsockname()[1]
        return port
