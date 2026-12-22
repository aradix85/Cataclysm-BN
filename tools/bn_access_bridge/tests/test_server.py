"""The tools, called in memory against a stand-in for the game."""

from __future__ import annotations

import dataclasses
import json
import os
from typing import Any

import pytest
from conftest import FakeGame, free_port
from mcp import Client
from mcp_types import CallToolResult, TextContent

from bn_access_bridge.config import Config
from bn_access_bridge.server import build
from bn_access_bridge.start import command, write_options

pytestmark = pytest.mark.anyio

SCREEN = {
    "taken": 3,
    "said": ["Zombie, hostile, 5 north"],
    "width": 20,
    "height": 4,
    "rows": ["Inventory", "  rock", "  stick", ""],
    "styles": [[1, 0, 20, 0, 7], [0, 0, 9, 3, 0]],
}


def text(result: CallToolResult) -> str:
    return "\n".join(block.text for block in result.content if isinstance(block, TextContent))


def answers_with(result: dict[str, Any]) -> Any:
    return lambda request: [{"id": request["id"], "result": result}]


async def call(config: Config, tool: str, arguments: dict[str, Any]) -> CallToolResult:
    async with Client(build(config)) as client:
        return await client.call_tool(tool, arguments)


async def test_observe_gives_speech_screen_and_the_marked_row(
    game: FakeGame, config: Config
) -> None:
    game.answer = answers_with(SCREEN)
    shown = text(await call(config, "bn_observe", {}))

    assert game.requests[0]["method"] == "observe"
    assert "taken: 3" in shown
    assert "  Zombie, hostile, 5 north" in shown
    assert "Inventory\n  rock\n  stick" in shown
    # The selected row, black on light gray; a coloured word without a background is no mark.
    assert "row 2, from column 1: 'rock', black on light gray" in shown
    assert "row 1" not in shown


async def test_press_sends_the_keys_and_what_the_client_saw(game: FakeGame, config: Config) -> None:
    game.answer = answers_with(SCREEN)
    result = await call(config, "bn_press", {"keys": ["i", "RETURN"], "taken": 2})

    assert result.is_error is False
    assert game.requests[0]["params"] == {"keys": ["i", "RETURN"], "taken": 2}


async def test_the_speech_of_a_late_answer_comes_with_the_next(
    game: FakeGame, config: Config
) -> None:
    # The first press starts something long: the game answers it only with the second
    # request, and the end line said in it must not be lost.
    def answer(request: dict[str, Any]) -> list[dict[str, Any]]:
        if request["id"] == 1:
            return []
        now = {"id": request["id"], "result": SCREEN}
        if request["id"] > 2:
            return [now]
        return [{"id": 1, "result": {**SCREEN, "said": ["You finish resting."]}}, now]

    game.answer = answer
    async with Client(build(config)) as client:
        first = await client.call_tool("bn_press", {"keys": ["5"]})
        second = text(await client.call_tool("bn_observe", {}))
        third = text(await client.call_tool("bn_observe", {}))

    assert first.is_error is True
    assert "did not wait for a key within 0.5 seconds" in text(first)
    assert "said:\n  You finish resting.\n  Zombie, hostile, 5 north" in second
    assert "You finish resting." not in third


async def test_a_late_look_says_it_is_not_a_key_it_waits_for(
    game: FakeGame, config: Config
) -> None:
    result = await call(config, "bn_observe", {})

    assert result.is_error is True
    assert "did not answer within 0.5 seconds" in text(result)


async def test_colours_name_the_letters_in_a_colour_of_their_own(
    game: FakeGame, config: Config
) -> None:
    game.answer = answers_with(SCREEN)
    shown = text(await call(config, "bn_observe", {"colours": True}))

    assert "row 1, from column 1: 'Inventory', brown on black" in shown
    assert "row 2, from column 1: 'rock', black on light gray" in shown


async def test_an_error_of_the_game_is_the_tool_error(game: FakeGame, config: Config) -> None:
    game.answer = lambda request: [{"id": request["id"], "error": "no key named Q!"}]
    result = await call(config, "bn_press", {"keys": ["Q!"]})

    assert result.is_error is True
    assert "no key named Q!" in text(result)


async def test_lua_gives_the_value(game: FakeGame, config: Config) -> None:
    game.answer = answers_with({"value": "42"})
    result = await call(config, "bn_lua", {"code": "return 6 * 7"})

    assert text(result) == "42"
    assert game.requests[0]["params"] == {"code": "return 6 * 7"}


async def test_a_game_that_does_not_run_says_how_to_start_it(config: Config) -> None:
    result = await call(dataclasses.replace(config, port=free_port()), "bn_observe", {})

    assert result.is_error is True
    assert "radix_process" in text(result)
    assert "bn_access_bridge.start" in text(result)


def test_the_start_passes_game_options_on(config: Config) -> None:
    started = command(config, ["--world", "Trial", "--record", "out/fault"])

    assert started[0] == str(config.executable)
    assert started[1:3] == ["--userdir", f"{config.user_folder}{os.sep}"]
    assert started[3:] == ["--world", "Trial", "--record", "out/fault"]


def test_the_bridge_settings_override_the_first_run_ones(config: Config) -> None:
    path = write_options(config)

    raw = path.read_bytes()
    assert not raw.startswith(b"\xef\xbb\xbf"), "the game drops every setting after a BOM"
    options = {entry["name"]: entry["value"] for entry in json.loads(raw)}
    assert options["SOUND_ENABLED"] == "false"
    assert options["USE_LANG"] == "en_US"
