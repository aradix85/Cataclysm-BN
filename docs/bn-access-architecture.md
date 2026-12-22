# BN-access: where things are, and what the code does not show

Reference for `CLAUDE.md`. It names files and symbols, never line numbers. Grep for a symbol before relying on it, and correct it here when it has moved. What a file does is in the file; here is only what cannot be seen there.

# OUR FILES

- `src/tts.{h,cpp}`: the way out to NVDA, loaded at runtime; one call, `output`, for speech and braille. In a test binary it writes to a recorder, with the bridge on to the bridge.
- `src/access_bridge.{h,cpp}`: the bridge. Requests queue from the socket's thread and are carried out at the seam, on the game's thread; `pass` is the seam with the bridge on. `src/access_bridge_socket.{h,cpp}`: the listener on the loopback address. `src/access_screen.{h,cpp}`: the text screen as rows and coloured stretches.
- `tools/bn_access_bridge`: the bridge's MCP server (Python, `mcp`), started by Claude Code through `.mcp.json`; `bridge.toml` holds the port, the wait per call and the game's user folder; `python -m bn_access_bridge.start [game options]` starts the game for it. Checks: `uv run ruff format --check .`, `uv run ruff check .`, `uv run mypy`, `uv run pytest`, in that folder; the CI job `bridge-server` runs the same.

# THE BRIDGE

- On when `BN_ACCESS_BRIDGE` names a port; a port that is not a number, or one that is taken, is reported in `config/debug.log` with `bridge:` and nothing listens. `BN_ACCESS_BRIDGE_SILENT` keeps NVDA silent.
- The seam sits inside `replay::input`, so a key from the bridge is recorded; during playback a key from the bridge is used up and ignored: do not press during a replay.
- Lua from the bridge runs at whatever key wait the game is in, also under an open screen or in the error screen.
- The text screen's stretches of colour count letters of the row's text, not cells: a wide letter takes two cells.
- `ws2_32` is linked by a `#pragma` in `src/access_bridge_socket.cpp`, which only MSVC reads; the only Windows build is MSVC's.
- `src/access_layer.{h,cpp}`: loads the layer, once at program start in a Lua state of its own and once in the state of each world.
- `src/access_zone.{h,cpp}`: the place as a whole: its size, how far she has been in it, the exits she knows (`exits_in_zone`), the kinds of place seen on the map (`known_places`). `knows_square` is the filter that everything about the world passes through.
- `src/access_places.{h,cpp}`: the game's two names for a place.
- `src/lua_actions.{h,cpp}`: commands of ours with a key that can be changed, and the hook `on_action`.
- `src/catalua_bindings_input.cpp` and `src/catalua_bindings_perception.cpp`: `InputContext` and `perception` in Lua.
- `src/*_hook.{h,cpp}`: the firing points, one per file, each with a test of the same name. A screen's hook fires once per round of its input loop, so also when the cursor moves.
- `data/access`: the layer; `CLAUDE.md` says what each file is for.
- `data/raw/keybindings/bn_access.json`: our keys.
- `build-data/bn-access`: the NVDA library with its licence, and the settings a first run needs.
- `build-scripts/bn_access_*`: build, coverage with its baseline, Lua check, check of the package, second attempt for a failed test.
- `tests/lua/bn_access/` for the logic; `check.reads` plays firings after one another and compares the last answer. `tests/*_hook_test.cpp`, `tts_test`, `access_*_test`, `hook_state_cache_test`, `bn_access_lua_test`.

# WHAT WE CHANGED IN UPSTREAM'S FILES

One call or one entry each, beside an existing line of the same kind.

- Binding and hooks: `src/catalua_bindings.{h,cpp}`, `src/catalua_bindings_game.cpp` (what must be in `gapi` can only be registered there), `src/catalua_luna_doc.h`, `src/catalua_hooks.{h,cpp}`, `src/catalua.cpp` (`resolve_hook_state` chooses the Lua state; `has_hooks` and `run_hooks` begin with it).
- Start: `src/main.cpp`, `src/init.cpp`.
- Package: `CMakeLists.txt` installs our `options.json` into `config`, and on Windows the NVDA library with its licence beside the executable.
- A firing point: `src/game.cpp` (action registry, `handle_key_blocking_activity`, `setup`, `look_around`, `list_items`, `list_monsters`), `src/handle_action.cpp` (before `look_up_action`, and at the top of `get_player_input`), `src/action.cpp` (`choose_direction`), `src/avatar_action.cpp` (`move`), `src/messages.cpp`, `src/popup.cpp`, `src/debug.cpp`, `src/ui.cpp`, `src/inventory_ui.cpp` with two accessors in the header, `src/advanced_inv.cpp`, `src/input.cpp` (`display_menu`), `src/main_menu.cpp`, `src/overmap/overmap_ui.cpp` (twice), `src/descriptions.cpp`, `src/morale.cpp`.
- `src/input.cpp` also gives the keybindings screen a selection, and `src/main_menu.cpp` registers `HELP_KEYBINDINGS`. These two change behaviour.
- The seam: `input_manager::get_input_event` in `src/input.cpp` gives `replay::input` the read through `access_bridge::input`, so a key from the bridge is recorded like a real one. `src/sdltiles.cpp`: `terminal_framebuffer` is no longer `static`, so that `access_screen` can read it.
- `src/debug.cpp` flushes the log at every line, so that it can be read while the game runs.
- `build-scripts/run-linux-test-shards.ts`: the second attempt for a failed group of tests.
- `data/mods/default.json`: our list.

# LUA STATES

- The state of a world exists from the moment its data loads until the world is left: also while a character is made. Everything registered in it is gone afterwards.
- Before a world only the state of the layer exists. A firing point must not test for the state of the world; `resolve_hook_state` answers.
- When both states have a handler, the world's runs. While a world is loading its state has no handlers of ours yet, so the layer's own answers.
- The layer's state is never destroyed: at the end of the program the order of destruction is not fixed.
- Registering a command twice replaces it; registering a hook twice makes it run twice. There is no reloading in a running game.
- A library of bindings must end in `luna::finalize_lib`, or every call stops the game.
- Lua catches `std::runtime_error` and what derives from it, nothing else.
- A world's objects are valid only while that world is loaded. Ask `gapi` each time.

# KEYS AND SCREENS

- The game waits for a key in three ways: the main loop (`game::handle_action`); the poll during an activity (`handle_key_blocking_activity`, ten times a second, where the main loop does not run and five commands are known); and the loop of each screen with its own `input_context`. A command of ours reaches the first two, never the third.
- `handle_input` answers `TIMEOUT`, `ERROR` or `ANY_INPUT` when nothing was pressed. The map and the look cursor get those several times a second, because they blink.
- Every ordinary menu is a `uilist` with the context `UILIST`, unless it names its own. The vehicle controls are one too.
- Not a `uilist`, and with a loop of its own: `query_popup`, `string_input_popup`, `choose_direction`, the opening screen, and the game's error screen. The error screen reads keys directly, so nothing of ours can be reached while it is open.
- `ESC` in play opens a menu; it does not cancel.
- A command of ours costs no time in the game: `handle_action_menu` returns `ACTION_NULL`.
- Bindings: `data/raw/keybindings` first, then the player's own file, which replaces the whole list of keys of a command.
- The text of a key: `input_context::get_desc`.
- The same function draws a zone and moves the look cursor; `on_look_around` stays silent for zones.

# WHAT THE GAME KNOWS ABOUT THE WORLD

- The map memory holds a tile's name or a symbol, one of the two, depending on how the game is drawn. Without tiles it is the symbol. `remembers_square` asks both.
- The flag `DOOR` is only on a closed door. An open door is recognised by what it closes into. A bar door has the flag on neither form.
- What a square shows in full: `game::print_all_tile_info`. What it says there and we do not, does not exist for the player.
- Hooks of upstream's that are ready to use: conversations (`on_dialogue_start`, `on_dialogue_option`, `on_dialogue_end`), hand to hand fighting, turns per creature, crafting and construction results.
- `src/ui_manager.h`: `set_cursor` gives the place of the selected row in `character_display`, `construction`, `crafting_gui`, `overmap_ui`, `ranged`, `perk_menu` and the text fields.

# NVDA

What the global working document says of sleep mode holds; in addition:
- Sleep mode is `NVDA+Shift+S`, or an add-on that sets it for the program. There a key does not stop speech: `executeGesture` in `source/inputCore.py` returns before that (read at release-2026.2).
- With speech mode off (`NVDA+S`) our speech is silent too.

# TESTS

- `src/main.cpp` and `src/messages.cpp` are not in the test binary; `add_msg` does nothing there. Keep what must be tested out of those files.
- `uilist` cannot be made in test mode, and `debugmsg` returns early there; their one line of ours is not covered.
