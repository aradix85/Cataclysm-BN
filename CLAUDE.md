# BN-access: a speaking layer for Cataclysm: Bright Nights

A fork of `cataclysmbn/Cataclysm-BN` that lets a blind player play with NVDA on Windows, in speech and braille. This file is the plan and the rules, for Claude. It says what holds now and what is to be made. A name in backticks exists; what is still to be made is in plain words.

Read when needed: `docs/bn-access-architecture.md` (where things are, traps in the engine, the lines we changed in upstream's files) and `docs/bn-access-building.md` (building, testing, running).

# GOAL

- The fork is the product: a download that a blind player starts and plays, with the same systems, choices and guides as anyone else.
- One streamlined experience: every screen answers in the same order, with the same keys, and through the game's own screens, keys and functions wherever they exist. A player who knows one screen knows them all.
- The layer makes the game readable, not easier. It says only what the player could know: what is in sight, or remembered by the game's own map memory.
- The session plays and tests, through the bridge. The owner is asked one thing, and only about something finished: is it pleasant to listen to.

# RULES FOR THE CODE

The global document's rules for code hold. Only for this project:

- Only at the border with the game a fault in our Lua is reported instead of taking the game down.
- No comment that repeats the code.
- **One line per file of upstream's**, calling a file of ours. New files never conflict.
- **C++ connects, Lua decides.** Wording is Lua and needs a restart, not a build.
- Lua logic is tested in Lua, C++ only where the two meet. Tell the owner in a sentence what a new test holds; she reads no code.

# DESIGN

**The seam**, to be made. Every key enters through `input_manager::get_input_event` (`src/input.cpp`). One call there, into a file of ours, serves two things. When the game asks for a key, everything said since the last one goes out as one utterance. When a key arrives, the next utterance replaces what is still being spoken. The same call lets the bridge hand over a key and collect the answer.

**The screen as text**, to be opened. In the tiles build the game keeps the whole text screen, letter by letter with colours, in `terminal_framebuffer` (`src/sdltiles.cpp`), and marks what is selected with a coloured background (`hilite`, `h_...`). One accessor gives it to us. The bridge uses it to see the screen without a picture. The layer uses it for **the general rule: say what the key changed.** The selected row that changed is said; a tab that changed is said before it; other text that changed waits for the detail key, F8. This one rule replaces a firing point per screen.

**Firing points** (`src/*_hook.cpp`) hand Lua what is not on the screen, or what the general rule cannot say well enough: a refused step, a creature seen by infrared, why an item cannot be chosen. A firing point that says no more than the general rule is removed.

**The layer** (`data/access`). `config.lua` joins hook and module and holds the limits. `words.lua` holds all wording, through `locale.gettext`. `lib/list.lua` is the one way a screen is read and the only maker of a row; `lib/place.lua` the only maker of a place. `lib/gather.lua` is the only file that asks the game. Every other module turns what a hook brings into a state for `list.lua`, without side effects. `lib/browse.lua` is a list of our own, for questions no screen answers. A new screen is a line in `config.lua` and a module of some twenty lines.

# HOW IT SPEAKS

- **Order in a row**: name, state, place, position. "Zombie, hostile, sees you, 5 north, 1 of 2." The same everywhere.
- **Opening**: name, number of rows, the row. No explanation of keys; those are said on request, as they are bound now.
- **Place**: in a list one of eight directions, "3 southeast". At a cursor both axes, "3 north, 2 east", because it is moved step by step. A level after it, "1 level down". The own square is "here". In our own list of places with the unit, "5 tiles south".
- **One key, one answer.** Several events make one utterance in the order they happened; equal lines become one with a count. Nothing is dropped.
- **Repeat**: F7 says the last utterance again and pages back, on every screen. During long work it says how far it is.
- **Detail**: F8 says what the row holds beyond the row: first where it stands (position, filter, totals), then the rest.
- **Result**: a key that changes something says what it did, with the consequence: "strength 10, 4 points left".
- **Tab**: name, number of rows, the row. Not the content.
- **Long text**: a list of sentences walked with the arrows.
- **Travel and long work**: what starts, how far or how long; silence; one line at the end, or where and why it stopped.
- **Entering a place**: when the name of the place under her changes, that name is said once, as the side panel shows it (`ACTIVE_OVERMAP_BUFFER.ter( u.abs_omt_pos() )->get_name()`, `src/panels.cpp`). During travel it is silent; the end line names the place.
- **Question**: what it is about, then the keys that answer, once. A direction question also names what the game marks as a target (`choose_adjacent_highlight`): "close where? closed wood door, north".
- **State is a word.** The game's functions give word and colour together (`get_hunger_description` and its family); the colour decides whether it is worth saying. A state that turns to a worse colour is said once, unasked, in the utterance of that turn.
- **Silence** means nothing is there. Every key of our own answers.
- Small letters, no words of the drawing ("MAIN MENU", "Unbound globally!").

# FIXED

- Follow upstream's `main` to its latest commit: merge it at the start of every working session. One branch of our own, `main`.
- The game runs in NVDA's sleep mode; what works there is in `docs/bn-access-architecture.md`.
- The tiles build, with text display as setting. Speech from the first screen, so the layer is not a mod.
- Keys: ours are F6 (the glance at the body), F7 (repeat), F8 (detail), F9 and F11; F7 and F8 as in mata's fork. F12 is the game's debug menu; F1, F2 and F4 are the game's in a few screens (help, text from a file, the Lua console). F3, F5 and F10 are free in play. A new key only for what is pressed constantly; everything else is reached through the action menu.
- Our default mod list holds only what helps a blind player.
- Nothing is offered to upstream by Claude; they accept only what a person wrote.
- Settled, do not propose again: speaking unasked at every step what comes into view; suppressing a repeated message by time; help that fights, eats or searches by itself.

# PLAN

In this order. A step is done when its milestone is reached; a milestone in the game through the bridge, with our mod list and with the heavy one (see Testing). Look up in both other forks how they solved the same screen before writing it.

**1. The seam and the bridge.** Everything inside the game process: keys go in where the game reads them, and the answer comes back when it next waits for a key. No fixed waits, no screen scraping, no files polled. Two examples to take from (read 22 December 2026):
- `CrimsonCrossBunker/Cataclysm-Cleanwater-Bomb`, a DDA fork under CC BY-SA 3.0, so adapted code needs only the credit. The game listens on loopback with a token, only when started with `--dev-bridge`; a small Python MCP server (`tools/dev_mcp`) starts, connects to and stops it, so the game can restart without the MCP server. Keys are taken at the input poll (`dev_bridge::try_pop_injected_key`, `src/legacy_frontends/sdl/sdltiles_input_polling.cpp`), and `ccb_send_keys` answers once they are used and the game waits again, with `settled` and `timed_out`. Also: Lua run on the game thread (`ccb_eval_lua`), errors returned as data with the error popups suppressed (`ccb_drain_errors`), and situations set up directly (`ccb_debug_action`: give an item, spawn a monster, teleport, quicksave).
- scarf005's `feat/mcp-tools` on `feat/engine-client` (both last changed 19 November 2026), where the game itself is the MCP server on stdio. Take the names and shapes of `bn.observe` (the screen as rows, with colours), `bn.press` (keys, answered with the screen at the next input boundary) and `bn.actions` (the bindings of the screen on top, with an `input_id` that refuses a stale key). Its other three tools need the 38,000 lines of his split of engine and client, which never reached `main`: PRs 10801 and 10796 closed unmerged on 15 November 2026, the stack after them on 22 November.

Build: the bridge hangs on the seam `main` already has, where `input_manager::get_input_event` reads through `replay::input` (`src/input.cpp`). The game listens on loopback, only when an environment variable names a port, with a user folder of its own, and runs apart from Claude Code (global document); our own small MCP server connects to it. Tools: those three on `terminal_framebuffer`; Lua on the game thread, to ask what the screen does not show and to set up a situation without playing to it; and what no bridge has, everything the layer said since the last key. How, decided 22 December 2026:
- One call in `get_input_event` wraps the read that `replay::input` is given, so a bridge key is recorded like a real one.
- Newline-delimited JSON, each client a thread of its own so that a second session never waits on the first, no token: local only is the global document's rule.
- The game thread does all the work, at each pass through the seam: it runs the waiting requests, hands over a queued key after the screen is drawn (a read with timeout 0), and answers the pending press when no key is left and the game waits (a timeout other than 0). A key the player typed meanwhile goes before the bridge's. A poll with timeout 0, as during an activity, never answers. The MCP server stops waiting after its limit, passes over the late answer by its id and puts its speech in front of the next answer, so no word is lost; a new press answers a pending one with an error and takes its place, so a key can break into an activity.
- In bridge mode every word goes to the bridge (a `tts::sink`) and on to NVDA, so that a session reads along while she plays; `BN_ACCESS_BRIDGE_SILENT`, which `bn_access_bridge.start` sets, keeps NVDA silent for a trial, and the game's sound is off in the bridge's user folder.
- The error screen reads its keys through the seam and the layer's `on_debugmsg` speaks the error, so an error comes back in the answer as the player hears it; nothing is suppressed.
- The seam counts the keys the game took (`taken`, our `input_id`); a press or Lua chunk with an older count is refused. `bn_actions` is not built: `input_context::input_context_stack` exists only on Android, so the screen's context needs one line in `input_context::handle_input`.
- The map drawn as text goes to `oversized_framebuffer`, the rest to `terminal_framebuffer` (`draw_window`, `src/sdltiles.cpp`): measure how they join.
- Measured 22 December 2026 in the game, through the server's connection: on the opening screen it gave back what the layer said, the screen and the marked rows; a key answered with the next line spoken in 0.26 s; Lua gave its value; an unknown key name an error. Not yet measured: the map, a world, the error screen, a long activity, reading along with a window. Still to build: a test of the socket with a client that leaves while an answer is pending; the global document's first queries (position, what is nearby, open screens), through `bn_lua` until they are tools.
- The MCP server is Python on the `mcp` library, as radix-mcp, with what radix-mcp measured: one call waits at most 50 seconds. Tools `bn_observe`, `bn_press`, `bn_lua` (MCP names take no `.`). It does not start the game: radix_process with outside=true does, through `bn_access_bridge.start`, because only that survives an update of the app.

Never drive from outside: `Kenja-mc/Cataclysm-BN` does (tmux, Xvfb, Lua typed into the console, menus written to a file), its suite takes two hours and delayed keys fail its tests; scarf005 closed his tmux bridge (PR 8222) as a failed experiment. The game starts without a window (`docs/bn-access-building.md`, Running the game), so it never takes the owner's focus; keys and the text screen work that way (measured 22 December 2026). `--seed`, `--world`, `--record` and `--replay` exist; a fault found is kept as a recording. *Milestone: the session starts a game, walks to a door, and reads back every word.*

**2. One answer per key**, with repeat. In C++, so every module gains. Only the word before loading goes out at once; while loading the seam is not passed, and grzezlo needed `input_manager::pump_events` for repeat there. Nothing is composed when neither NVDA nor the bridge listens: grzezlo measured an eight-hour wait at 282 ms with speech and 143 ms without. Stopping speech that is still running matters little to the owner; it needs no measuring of its own. *Milestone: what one key causes is heard as one utterance, and the repeat key says it again.*

**3. The general rule.** Measure it on five screens that are silent now: options, traits while making a character, crafting, the character sheet, work on a vehicle. In eleven of seventeen screens checked in the source the selected row has a marked background; `mutation_ui`, `npctalk`, `armor_layers`, `messages`, `scores_ui` and `computer_session` mark it otherwise or have no selection: find out how. Also: `messages` as one row per message, newest first, as grzezlo did; returning from a screen says the row of the one below again; rows the game skips as unavailable (`uilist::hilight_disabled` is off by default) are greyed but in sight for a sighted player, so find how they reach her, with the reason. Then hold every existing module against it and remove what it makes superfluous. *Milestone: every screen the coverage script names answers each key.*

**4. Choose and let walk.** How the owner plays, so before everything below. The line on entering a place (HOW IT SPEAKS) is built here. *Milestone: from the shelter to a named building, in, through every room and to the stairs, without a step by hand.*
- Enter on a row of the F9 list walks there: `route_next_to` (`src/travel/travel_destination.h`) and `Character::set_destination`.
- Enter on the unexplored side walks to the nearest known, reachable square at that edge. Check that a route goes over remembered squares out of sight; for stairs it does.
- Enter on a kind of place in F11 puts the map cursor on the nearest one; the game's own travel key does the rest. Add mission target, own notes and camps above the kinds.
- Furniture in the F9 list, once per kind, the nearest.
- The game already walks to a chosen square (T, at the look cursor and in the list of things in view), to remembered stairs, and through closed doors. Say that the key exists; build nothing beside it.

**5. Typing.** One firing point in `string_input_popup`. First find out whether NVDA still says typed letters in sleep mode. Weigh shipping `CLEAR_NUMERIC_INPUT` on: a number field in the options then opens empty. *Milestone: a filter, a search term and a name, every letter heard, also a deleted one.*

**6. World and character.** *Milestone: a chosen world and a chosen character on a fresh install.* From here on the general rule does the reading; go through the screens with the bridge and add only what is missing. Known from players of the other fork: chosen or not comes before the description; rolling again reads the new character; a profession says its skills and things; the summary can be walked through. Scenarios can be asked for in Lua.

**7. The body.** *Milestone: bleeding, hunger, cold and load are known in time.* The character sheet; F6, the glance that names only what is wrong and whether an enemy sees her; the side panel as a list, one row per panel she has switched on (`panel_manager`), through the action menu. It also answers during a long activity. The time of day without a watch is `sundial::text`, which the side panel shows.

**8. Fighting at range.** *Milestone: target, shot, result.* Context `TARGET` in `src/ranged.cpp`. Set `RETARGET_MODE` to `CLOSEST` in the settings we ship.

**9. People.** *Milestone: a conversation, a trade, a mission.* Conversations have hooks of upstream's.

**10. Making.** *Milestone: something crafted, built, and put on a vehicle.* Lua has constructions, their requirements, and hooks on completion and on failure (`on_construction_complete`, `on_construction_fail`). For vehicles ask "what can I add, and where", not "what fits here"; `requirement_data:list_missing` says why not.

**11. Driving.** *Milestone: a car driven to a place on the map without a collision.* Automatic driving exists, across levels too (`src/vehicle/vehicle_autodrive.cpp`). By hand: speed, heading, the first obstacle on the path.

**12. The rest**, in the order the bridge meets it: bionics, mutations, spells, martial arts, perks, reading (maps found as items too), computers, death, scores, the managers for safe mode and pick-up, help (the drawn compass `<HELP_DRAW_DIRECTIONS>` said as directions with their keys), the tutorial (it skips the normal start; grzezlo's was silent for that reason).

**13. Release.** What it does and does not do, the keys, the mods that are on, the credits, that it is a changed program. On many laptops the F-row needs Fn. Check whether a player's own `keybindings.json` hides our default keys; mata found that it does in DDA.

**14. A reason to have a base.** One follower, one errand, a return that changes what the player can do. A follower finishes a job, such as pulping a corpse, before walking back. The design is in `git show 29192b0c2f:docs/bn-access-brief.md`, phase 10.

# AFTER A MERGE OF UPSTREAM

1. Look at [bn-client-egui](https://github.com/cataclysmbn/bn-client-egui) and the branches `feat/engine-client` and `feat/mcp-tools`: a separate client by upstream's scarf005, meant for screen readers through AccessKit, and the tools an agent plays it with. On 22 December 2026 the client was a prototype under AGPL-3.0, last changed 12 November, not yet tried with NVDA by its own TODO, and it needs the split of engine and client, whose PRs were closed. Once they are in `main`, move our bridge onto them, and stop and weigh with the owner whether this fork is still needed.
2. Merge `upstream/main`. Check that every `#include` of ours resolves, and compare `build-scripts/bn_access_build.cmd` and `.github/workflows/bn-access-ci.yml` with upstream's `build.yml`.
3. Read the title of every new commit, and the diff of each that touches a screen, system or hook the plan names. Write in the merge commit what breaks; write what the plan can use at the step it helps, under the game's own name.
4. Run `build-scripts/bn_access_coverage.py`: it names new screens, commands and hooks, and firing points of ours that vanished. Record the result with `--record` in the merge commit.
5. Count which bundled mods open windows of their own (`UiList`, `QueryPopup`, `PopupInputStr` in `data/mods`).

# TESTING

- The heavy mod list, because the owner plays with many mods and length is what breaks a list: `exotic_ammo`, `aftershock`, `crt_expansion`, `DinoMod`, `civilians`, `Arcana`, `MagicalNights`, from the registry mods a release bundles `Cata++` and `MST_Extra`, and from the registry by hand `fallout_combined` (Fallout New England Combined) once it loads on `main` again (`docs/bn-access-building.md`). These are the ids a mod list uses; the registry names the first two `cata` and `mst_extra`.

# SOURCES AND CREDIT

Everything taken over is named, with a link, in the commit, in the credits of the release, and at the top of a file that holds adapted code. All have the licence CC BY-SA 3.0.

- [grzezlo](https://github.com/grzezlo/Cataclysm-DDA-accessible): the agreements on how things sound (`ACCESS_TODO.md`), one utterance per turn, travel and long work, long text, the targets of a direction question, a worse state said once, and what its reviews measured.
- [mata](https://github.com/MarsBhuntamata/Cataclysm-DDA-Accessibility-test), with Shane (`shane12300`), Flameborn and techmaster20: the widest reach of screens, Shane's row and glance at the body, the keys F7 and F8, driving to a chosen place. What players say of it: [the thread](https://forum.audiogames.net/topic/60893/cataclysm-dark-days-ahead-second-branch/).
- scarf005: the shape of our bridge, from `feat/mcp-tools`.
- [Cataclysm: Cleanwater Bomb](https://github.com/CrimsonCrossBunker/Cataclysm-Cleanwater-Bomb) (CrimsonCrossBunker): the bridge inside the game, its MCP server apart from the game, and Lua to set up a situation. With the makers of both games.

Thanked on 22 December 2026: Cleanwater Bomb in its discussion 1528, scarf005 on his PR 10801. Mata was pointed to Cleanwater Bomb's bridge on PR 16 of mata's fork; if mata asks how our speech channel fits, all their speech passes `narration_service` (their `src/accessibility.cpp`), where a backend can hand it to a bridge instead of NVDA.

# WORKING HERE

- Commit and push to `main` of `aradix85/Cataclysm-BN` when a step is done. `upstream` is the other remote, so pass `--repo aradix85/Cataclysm-BN` to every `gh` call.
- The source settles a question, not this file. Correct this file when a name has moved.
- A finished step leaves the plan; what it built is described in the architecture file, once.

# NOW

Step 1. The bridge and its server are built and tested; next is the milestone through `bn_press`, then `bn_actions` and the map. The server reaches a session only after Claude Code has loaded `.mcp.json` at a session's start and the owner has approved it there, once; the tools then ask for permission at their first call. Until then the server's `Connection` can be used from a script.

Waiting for the owner: GitHub does not run the fork's workflows until she presses the re-enable button on its Actions page (`docs/bn-access-building.md`); until then a push is not built or tested there.
