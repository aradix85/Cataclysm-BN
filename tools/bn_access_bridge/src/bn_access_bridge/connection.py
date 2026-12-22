"""The line to the game: one JSON request per line, one JSON answer per line.

A press can be answered later than the call that sent it waits; that answer arrives before
the next one and is passed over by its id, but what the layer said in it is kept and put in
front of the next answer's speech, so that no word is lost. When the game has gone, the next
call connects again, so a restarted game needs nothing from the server.
"""

from __future__ import annotations

import json
import socket
import threading
import time
from typing import Any


class GameGone(Exception):
    """The game does not listen: not started, still loading, or stopped."""


class Connection:
    def __init__(self, port: int) -> None:
        self._port = port
        self._socket: socket.socket | None = None
        self._pending = b""
        self._next_id = 1
        self._lock = threading.Lock()
        self._late_speech: list[str] = []

    def request(self, method: str, params: dict[str, Any], wait: float) -> dict[str, Any] | None:
        """The answer, or None when the game did not answer within `wait` seconds."""
        with self._lock:
            request_id = self._next_id
            self._next_id += 1
            line = json.dumps({"id": request_id, "method": method, "params": params})
            self._send(line.encode() + b"\n")
            deadline = time.monotonic() + wait
            while (answer := self._read_line(deadline)) is not None:
                parsed: dict[str, Any] = json.loads(answer)
                said = parsed.get("result", {}).get("said")
                if said is None:
                    if parsed.get("id") == request_id:
                        return parsed
                    continue
                if parsed.get("id") != request_id:
                    self._late_speech += said
                    continue
                parsed["result"]["said"] = self._late_speech + said
                self._late_speech = []
                return parsed
            return None

    def _send(self, data: bytes) -> None:
        for attempt in (1, 2):
            try:
                if self._socket is None:
                    self._socket = socket.create_connection(("127.0.0.1", self._port), timeout=5)
                    self._pending = b""
                self._socket.sendall(data)
                return
            except OSError as err:
                self._close()
                if attempt == 2:
                    raise GameGone(str(err)) from err

    def _read_line(self, deadline: float) -> str | None:
        assert self._socket is not None
        while b"\n" not in self._pending:
            left = deadline - time.monotonic()
            if left <= 0:
                return None
            self._socket.settimeout(left)
            try:
                chunk = self._socket.recv(65536)
            except TimeoutError:
                return None
            except OSError as err:
                self._close()
                raise GameGone(str(err)) from err
            if not chunk:
                self._close()
                raise GameGone("the game closed the connection")
            self._pending += chunk
        line, _, self._pending = self._pending.partition(b"\n")
        return line.decode()

    def _close(self) -> None:
        if self._socket is not None:
            self._socket.close()
        self._socket = None
