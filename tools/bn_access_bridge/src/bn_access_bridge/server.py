"""The server and its three tools. `build(config)` is a factory, so tests can build one."""

from __future__ import annotations

from typing import Any

from mcp.server import MCPServer
from mcp.server.mcpserver.exceptions import ToolError
from mcp_types import ToolAnnotations

from bn_access_bridge import render
from bn_access_bridge.config import Config
from bn_access_bridge.connection import Connection, GameGone

# Observing changes nothing in the game, but it hands over the speech only once.
LOOKS = ToolAnnotations(read_only_hint=True, idempotent_hint=False)
ACTS = ToolAnnotations(read_only_hint=False, destructive_hint=False)

OBSERVE = (
    "What the game shows now, and what the layer said since the last answer. `colours` "
    "also lists the letters in a colour of their own, such as rows greyed out."
)
PRESS = (
    "Press keys, by the names of the keybindings: `j`, `RETURN`, `ESC`, `F7`, `CTRL+S`. "
    "Answers when the game waits for the next key: what the layer said, and the screen. "
    "`taken`, from an earlier answer, refuses the keys when the game has moved on."
)
LUA = (
    "Run Lua in the game, in the world's state or before a world in the layer's own, and "
    "give the first value it returns as text. It can change the world: set up a situation "
    "with it, or ask what the screen does not show."
)
NOT_RUNNING = (
    "The game does not answer on port {port}: {reason}. Start it with radix_process, "
    "outside=true, in the clone: `uv run --directory tools/bn_access_bridge python -m "
    "bn_access_bridge.start`, and wait for the opening screen. If it runs, the lines with "
    "'bridge:' in {log} say why it does not listen."
)
NO_KEY_WAIT = (
    "The game did not wait for a key within {wait:g} seconds, as during loading or a long "
    "activity. What it says meanwhile comes with the next answer; observe to see where it is."
)
NO_ANSWER = (
    "The game did not answer within {wait:g} seconds: it answers when it next reads a key, "
    "which a long load or a frozen game delays."
)


def build(config: Config) -> MCPServer[None]:
    connection = Connection(config.port)
    mcp: MCPServer[None] = MCPServer("bn-access-bridge")
    log = config.user_folder / "config" / "debug.log"

    def ask(method: str, params: dict[str, Any]) -> dict[str, Any]:
        try:
            answer = connection.request(method, params, config.wait_seconds)
        except GameGone as err:
            raise ToolError(NOT_RUNNING.format(port=config.port, reason=err, log=log)) from err
        if answer is None:
            late = NO_KEY_WAIT if method == "press" else NO_ANSWER
            raise ToolError(late.format(wait=config.wait_seconds))
        if "error" in answer:
            raise ToolError(answer["error"])
        result: dict[str, Any] = answer["result"]
        return result

    def with_taken(params: dict[str, Any], taken: int | None) -> dict[str, Any]:
        return params if taken is None else {**params, "taken": taken}

    @mcp.tool(description=OBSERVE, annotations=LOOKS)
    def bn_observe(colours: bool = False) -> str:
        return render.now(ask("observe", {}), colours)

    @mcp.tool(description=PRESS, annotations=ACTS)
    def bn_press(keys: list[str], taken: int | None = None, colours: bool = False) -> str:
        return render.now(ask("press", with_taken({"keys": keys}, taken)), colours)

    @mcp.tool(description=LUA, annotations=ACTS)
    def bn_lua(code: str, taken: int | None = None) -> str:
        return str(ask("lua", with_taken({"code": code}, taken))["value"])

    return mcp
