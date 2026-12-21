# BN-access: a speaking layer for Cataclysm: Bright Nights

A fork of `cataclysmbn/Cataclysm-BN` that lets a blind player play with NVDA on Windows, in speech and braille. This file is the plan and the rules, for Claude. It says what holds now and what is to be made; git has the past. A name in backticks exists; what is still to be made is in plain words. One place per fact: change it there, never add a second one.

Read when needed: `docs/bn-access-architecture.md` (where things are, traps in the engine, the lines we changed in upstream's files) and `docs/bn-access-building.md` (building, testing, running).

# GOAL

- The fork is the product: a download that a blind player starts and plays, with the same systems, choices and guides as anyone else.
- Measure: what a player can do unaided, not how much is said.
- The layer makes the game readable, not easier. It says only what the player could know: what is in sight, or remembered by the game's own map memory.
- The session plays and tests, through the bridge. The owner is asked one thing, and only about something finished: is it pleasant to listen to.

# RULES FOR THE CODE

- **Close to the game.** Use its screens, keys, words, lists and functions. Ask it; do not work it out again. Something of our own only where the game has nothing.
- **As general as possible.** One rule at the place every case passes through. An exception per screen means that the rule is wrong.
- **Modular**: one subject per file. **Driven by data**: which hook goes to which module, distances, limits and words are tables.
- **Lean**: KISS, DRY, YAGNI. Nothing for later, nothing for show, no safety nets, no comment that repeats the code. It fails hard at the place of the fault. Only at the border with the game a fault in our Lua is reported instead of taking the game down.
- **One line per file of upstream's**, calling a file of ours. New files never conflict.
- **C++ connects, Lua decides.** Wording is Lua and needs a restart, not a build.
- **Refactor first**, in a commit of its own, then build. Existing code of ours has no protection: what breaks these rules is changed.
- **Tests hold the rules.** Lua logic is tested in Lua, C++ only where the two meet. Tell the owner in a sentence what a new test holds; she reads no code.
- Code or ideas from others meet the same rules, with credit (see Sources).

# DESIGN

**1. The seam.** Every key enters through `input_manager::get_input_event` (`src/input.cpp`). One call there, into a file of ours, serves two things. When the game asks for a key, everything said since the last one goes out as one utterance. When a key arrives, the next utterance replaces what is still being spoken. The same call lets the bridge hand over a key and collect the answer.

**2. The screen as text.** In the tiles build the game keeps the whole text screen, letter by letter with colours, in `terminal_framebuffer` (`src/sdltiles.cpp`), and marks what is selected with a coloured background (`hilite`, `h_...`). One accessor gives it to us. The bridge uses it to see the screen without a picture. The layer uses it for **the general rule: say what the key changed.** The selected row that changed is said; a tab that changed is said before it; other text that changed waits for the detail key. This one rule replaces a firing point per screen.

**3. Firing points** (`src/*_hook.cpp`) hand Lua what is not on the screen, or what the general rule cannot say well enough: a refused step, a creature seen by infrared, why an item cannot be chosen. A firing point that says no more than the general rule is removed.

**4. The layer** (`data/access`): one table that joins hook and module; modules without side effects, from data to a row; one file that turns a row into a sentence; one table with all wording, through `locale.gettext`; one list of our own (`browse`) for questions no screen answers.

# HOW IT SPEAKS

- **Order in a row**: name, state, place, position. "Zombie, hostile, sees you, 5 north, 1 of 2." The same everywhere.
- **Opening**: name, number of rows, the row. No explanation of keys; those are said on request, as they are bound now.
- **Place**: in a list one of eight directions, "3 southeast". At a cursor both axes, "3 north, 2 east", because it is moved step by step. A level after it, "1 level down". The own square is "here". On the map with the unit, "5 tiles south".
- **One key, one answer.** Several events make one utterance in the order they happened; equal lines become one with a count. Nothing is dropped.
- **Repeat**: one key says the last utterance again and pages back, on every screen.
- **Result**: a key that changes something says what it did, with the consequence: "strength 10, 4 points left".
- **Tab**: name, number of rows, the row. Not the content.
- **Long text**: a list of sentences walked with the arrows.
- **Travel and long work**: what starts, how far or how long; silence; one line at the end, or where and why it stopped.
- **Question**: what it is about, then the keys that answer, once.
- **State is a word.** The game's functions give word and colour together (`get_hunger_description` and its family); the colour decides whether it is worth saying.
- **Silence** means nothing is there. The end of a list is silent. Every key of our own answers.
- Small letters, no words of the drawing ("MAIN MENU", "Unbound globally!"). Speech and braille get the same text. No sounds.

# FIXED

- Merge stable releases of upstream only, about four a year; never `main`. One branch of our own, `main`.
- NVDA only. The game runs in NVDA's sleep mode, where a key does not stop speech and NVDA's repeat does not work.
- The tiles build, with text display as setting. Speech from the first screen, so the layer is not a mod.
- Keys: F9 and F11 are ours, F12 is the game's, the rest of the F-row is free. No Alt plus letter, no numpad. A new key only for what is pressed constantly; everything else is reached through the action menu.
- Our default mod list holds only what helps a blind player.
- Nothing is offered to upstream by Claude; they accept only what a person wrote.
- Settled, do not propose again: speaking unasked at every step what comes into view; suppressing a repeated message by time; help that fights, eats or searches by itself.

# PLAN

In this order. A step is done when the session has done its milestone through the bridge, with our mod list and with the heavy one (see Testing). Look up in both other forks how they solved the same screen before writing it.

**1. Clean the layer.** Lua only, no build. One table for the 22 handlers in `data/access/main.lua` instead of 20 equal loops. One place for the words of place, level and group, now written in up to three modules. One sentence maker with the order above. Limits into data, wording into one table. Out: `say_split`, `speech_only`, `braille_only`, `silence`, `available` and their C++ bindings, and the queries in `perception` that nothing uses. *Milestone: the tests pass, and one of them holds the order of a row for every module.*

**2. The seam and the bridge.** On through an environment variable, with a user folder of its own. Keys in from a folder, answers out with a number, the screen as text on request. First find out whether the game runs without a window (`SDL_VIDEO_DRIVER=offscreen`, as upstream's tests do), so that it never takes the owner's focus. `--seed`, `--world`, `--record` and `--replay` exist; a fault found is kept as a recording. *Milestone: the session starts a game, walks to a door, and reads back every word.*

**3. One answer per key**, with repeat. In C++, so every module gains. Only the word before loading goes out at once. *Milestone: ten rows down in one second, and only the tenth is heard.*

**4. The general rule.** Measure it on five screens that are silent now: options, traits while making a character, crafting, the character sheet, work on a vehicle. In eleven of seventeen screens checked in the source the selected row has a marked background; `mutation_ui`, `npctalk`, `armor_layers`, `messages`, `scores_ui` and `computer_session` mark it otherwise or have no selection: find out how. Then hold every existing module against it and remove what it makes superfluous. *Milestone: every screen the coverage script names answers each key.*

**5. Choose and let walk.** How the owner plays, so before everything below. *Milestone: from the shelter to a named building, in, through every room and to the stairs, without a step by hand.*
- Enter on a row of the F9 list walks there: `route_next_to` (`src/travel/travel_destination.h`) and `Character::set_destination`.
- Enter on the unexplored side walks to the nearest known, reachable square at that edge. Check that a route goes over remembered squares out of sight; for stairs it does.
- Enter on a kind of place in F11 puts the map cursor on the nearest one; the game's own travel key does the rest. Add mission target, own notes and camps above the kinds.
- Furniture in the F9 list, once per kind, the nearest.
- The game already walks to a chosen square (T, at the look cursor and in the list of things in view), to remembered stairs, and through closed doors. Say that the key exists; build nothing beside it.

**6. Typing.** One firing point in `string_input_popup`. First find out whether NVDA still says typed letters in sleep mode. *Milestone: a filter, a search term and a name, every letter heard, also a deleted one.*

**7. World and character.** *Milestone: a chosen world and a chosen character on a fresh install.* From here on the general rule does the reading; go through the screens with the bridge and add only what is missing. Known from players of the other fork: chosen or not comes before the description; rolling again reads the new character; a profession says its skills and things; the summary can be walked through. Scenarios can be asked for in Lua.

**8. The body.** *Milestone: bleeding, hunger, cold and load are known in time.* The character sheet, and one command that names only what is wrong and whether an enemy sees her. It also answers during a long activity.

**9. Fighting at range.** *Milestone: target, shot, result.* Context `TARGET` in `src/ranged.cpp`. Set `RETARGET_MODE` to `CLOSEST` in the settings we ship.

**10. People.** *Milestone: a conversation, a trade, a mission.* Conversations have hooks of upstream's.

**11. Making.** *Milestone: something crafted, built, and put on a vehicle.* Lua has constructions, their requirements and a hook on completion. For vehicles ask "what can I add, and where", not "what fits here"; `requirement_data:list_missing` says why not.

**12. Driving.** *Milestone: a car driven to a place on the map without a collision.* Automatic driving exists. By hand: speed, heading, the first obstacle on the path.

**13. The rest**, in the order the bridge meets it: bionics, mutations, spells, martial arts, perks, reading, computers, death, scores, the managers for safe mode and pick-up, the tutorial.

**14. Release.** What it does and does not do, the keys, the mods that are on, the credits, that it is a changed program.

**15. A reason to have a base.** One follower, one errand, a return that changes what the player can do. The design is in `git show 29192b0c2f:docs/bn-access-brief.md`, phase 10.

# AFTER A RELEASE OF UPSTREAM

1. Look at [bn-client-egui](https://github.com/cataclysmbn/bn-client-egui) and the branch `feat/engine-client`: a separate client by upstream's scarf005, meant for screen readers. Once that branch is in `main`, stop and weigh with the owner whether this fork is still needed.
2. Merge the tag. Check that every `#include` of ours resolves, and compare `build-scripts/bn_access_build.cmd` and `.github/workflows/bn-access-ci.yml` with upstream's `build.yml`.
3. Run `build-scripts/bn_access_coverage.py`: it names new screens, commands and hooks, and firing points of ours that vanished. Record the result with `--record` in the merge commit.
4. Count which bundled mods open windows of their own (`UiList`, `QueryPopup`, `PopupInputStr` in `data/mods`).

# TESTING

- The heavy mod list, because the owner plays with many mods and length is what breaks a list: `exotic_ammo`, `aftershock`, `crt_expansion`, `DinoMod`, `civilians`, `Arcana`, `MagicalNights`, and from the fetched mods Cata++ and MST Extra.
- Upstream's own tests fail now and then: read which one failed first.
- Silence: read `config/debug.log`, then put a temporary mark at each step of the chain.

# SOURCES AND CREDIT

Everything taken over is named, with a link, in the commit, in the credits of the release, and at the top of a file that holds adapted code. All have the licence CC BY-SA 3.0.

- [grzezlo](https://github.com/grzezlo/Cataclysm-DDA-accessible): the agreements on how things sound (`ACCESS_TODO.md`), one utterance per turn, travel and long work, long text.
- [mata](https://github.com/MarsBhuntamata/Cataclysm-DDA-Accessibility-test), with Shane (`shane12300`), Flameborn and techmaster20: the widest reach of screens, Shane's row and glance at the body, driving to a chosen place. What players say of it: [the thread](https://forum.audiogames.net/topic/60893/cataclysm-dark-days-ahead-second-branch/).
- scarf005 and the makers of both games.

# WORKING HERE

- Conversation in Dutch; this file, code and commits in English. Commit and push to `main` of `aradix85/Cataclysm-BN` when a step is done; say that AI helped. `upstream` is the other remote; pass `--repo` to `gh`.
- The source settles a question, not this file. Correct this file when a name has moved.
- No formatter over this file or `docs/bn-access-*.md`.
- A finished step leaves the plan; what it built is described in the architecture file, once.

# NOW

Step 1. The merge with v0.14.0 is in; its first build decides whether something must be repaired first.
