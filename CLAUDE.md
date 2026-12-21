# Cataclysm: Bright Nights — a speaking layer for blind players (NVDA)

**This document is the project as it stands.** Claude Code loads it at the start of every session. Write the rule and not the story; a date only on a measurement, a version or someone else's work. One place per fact; updating is replacing. Two reference files carry the detail and are read when needed: `docs/bn-access-architecture.md` (where everything lives, what is invisible in the code, the lines we changed in upstream's files) and `docs/bn-access-building.md` (building, testing, running). The long working brief this replaces is in git: `git show 29192b0c2f:docs/bn-access-brief.md`.

Conversation in Dutch; this document, code, comments and commits in English, because the fork is public and others read along. Never run a formatter over these three files.

# WHERE IT STANDS

Measured on 21 December 2026.

- **Paused since 29 October 2026**, because upstream changed faster than the fork could follow, and because it is not the owner's kind of game.
- **The folder is the clone**, `aradix85/Cataclysm-BN`, with `upstream` as the second remote. It is a partial clone: file contents arrive when they are first needed, so old history needs a connection.
- **Merged with the stable release v0.14.0** of 15 December. Every firing point of ours survived; the coverage script says so. Upstream's `main` is 46 commits further, which is left alone.
- **What the layer does not speak that is new**: one screen, `PERKS` in `src/perk_menu.cpp`, with its key Control+P.
- **Builds**: `build-scripts/bn_access_build.cmd` builds here, `.github/workflows/bn-access-ci.yml` on GitHub at every push to `main`, and it publishes only after the tests passed. The old scripts folder `werk\` is lost; `docs/bn-access-building.md` says what each script knew.
- One branch, `main`.

# THE GOAL, AND HOW IT IS JUDGED

**The fork is the product**: a build that a blind player downloads and plays, for the lists of accessible games. Upstream taking over a part is welcome and is not the point.

**Depth, not coverage.** The same systems, choices, wiki and guides as a sighted player. A recipe list that reads out in full is completely accessible and completely unusable. The layer is judged by what a player can do, never by how much it says.

**The layer makes the game readable, not easier.** It says only what the player could have found out: what is in sight, or seen before and remembered by the game's own map memory.

**The session plays, the owner judges.** She finds the game dead and depressing to play, so playing it is not her job: the session walks, fights and searches for faults through the bridge, reads what the layer said, and repairs it. She is asked for one thing only, and only when a piece is finished: whether it is pleasant to listen to. Nobody else can answer that, and a green test does not.

**Maintenance is part of it.** Upstream adds screens; the coverage script reports them after a merge.

# TWO DECISIONS BEFORE ANY CODE

**1. Do the makers do it themselves?** One of upstream's maintainers, scarf005, is building a separate client, [bn-client-egui](https://github.com/cataclysmbn/bn-client-egui), described as "screen-reader-accessible", with AccessKit. The game describes every open screen and what can be done on it over a text protocol, so a client needs no knowledge of the game's rules. If that lands, most of our firing points are superfluous: a speaking client would need no fork at all.

- State on 21 December 2026: a prototype. The client's last commit is of 12 November. The side in the game is on the branch `feat/engine-client`, 17 commits, 518 behind `main`; the attempt to put it in `main` (pull request 10796, some 40,000 lines) was closed. The two follow-ups it names could not be opened.
- Its own list of open work starts with: check with NVDA on Windows that it reads correctly. Map squares are painted there and not readable one by one.
- **So look at it first on every return**: the two repositories, and whether the branch is in `main`. Is it alive, then a test with NVDA and a report from a blind player is worth more than another screen of ours. Is it still, then go on here, and give the large phases (making a character, crafting) the shape in which they could move to it: the wording apart from the game, as it is now.

**2. Follow releases, not `main`.** Upstream now publishes a stable version about every three months: v0.12.0 on 30 May, v0.13.0 on 25 September, v0.14.0 on 15 December 2026. `main` took 253 commits in October, 288 in November and 319 in December up to the 21st. **The fork merges a stable release and nothing in between**, except a fix that is needed at once. That takes away the reason the project stopped. A player's saves stay on one version, the guides match, and the coverage script runs four times a year instead of every week.

# WHAT OTHERS BUILT, AND WHAT WE TAKE FROM IT

Two forks of the mother game Dark Days Ahead speak as well. Both have the same licence as ours, CC BY-SA 3.0, so code may be adapted with credit. Read on 21 December 2026, not played.

- **mata's fork**, [Cataclysm-DDA-Accessibility-test](https://github.com/MarsBhuntamata/Cataclysm-DDA-Accessibility-test), with work by Shane (`shane12300`) and Flameborn, following techmaster20's earlier one. Wide, alive, played by several blind players; their reports are in [the forum thread](https://forum.audiogames.net/topic/60893/cataclysm-dark-days-ahead-second-branch/). The way it is built is not an example: 5614 lines added in 79 of the game's files, against 322 lines in 25 for ours. Shane's parts are the exception, and are built as ours are: gathering, wording and speaking apart, with tests.
- **grzezlo's fork**, [Cataclysm-DDA-accessible](https://github.com/grzezlo/Cataclysm-DDA-accessible). Still since October. The best thought out of the three: fixed agreements on how a list, a tab, a value and a long text sound (`ACCESS_TODO.md`), wording apart from the game, and per part whether a blind player confirmed it. A good part was never tried by a player: its list of test scenarios has 185 entries, all still open.

**Credit where it is due.** Every idea or piece of code from someone else is named in the commit that brings it in and in the credits of the release, with a link: mata, Shane, Flameborn, techmaster20, grzezlo, scarf005 and the makers of both games. Code that is adapted also names its source at the top of the file.

**Taken over**, each in the place where it belongs below:

- One utterance per key, replacing what was still being said (grzezlo; confirmed there in a fight with several monsters).
- Repeat the last thing said, on every screen (both forks have it; grzezlo answers it in one place, mata per screen).
- Long text as a list of sentences the player walks through (grzezlo).
- What a key did is said when the screen only redraws: marked, expanded, sorted, rolled again (Shane, and complaints in the thread).
- A glance at the body that names only what is wrong, and whether an enemy sees you (Shane).
- Travelling: one summary at the start, silence on the way, one line on arrival or when it stops (grzezlo).
- Long work: what starts and how long it takes, silence, one result; progress on request (grzezlo).
- Driving: speed and heading when they change, the first obstacle on the vehicle's path (grzezlo), and driving to a chosen place (mata).
- Choosing a kind of place moves the map cursor to the nearest one. Our own list of known places was adapted that way for mata's fork.

**Not taken over, and why:**

- **The radar** that reports every door and side passage while walking (Shane). It is well made, but it speaks unasked at every step; here F9 answers when asked. Reopen when she misses it.
- **Status as a copy of the sidebar** (Shane). In Dark Days Ahead the sidebar is data that can be walked through; in Bright Nights dozens of functions draw it. What it says is taken, how is not.
- **Dropping a message that was also said in the last five seconds, and letting every bad message interrupt** (mata). The first hides a second miss, the second leaves only the last of several hits.
- **Alt plus a letter for every command** (grzezlo), and more keys on the F-row (mata). See the key budget.
- **"Top" and "bottom" where a list wraps** (grzezlo). The position already says it.
- **Random worlds and characters, and automatic help that fights, eats or searches** (mata, techmaster20). Walking to a chosen place is the exception, because the game does that itself.
- **Other screen readers** through Prism (mata, Flameborn). NVDA only, because that is what can be tested here. Prism is the way when someone asks for it.

**What ours does better, and stays**, all of it below the surface: exits and unexplored parts from the map memory instead of only what is in sight; the layer outside the game's own files; speech from the very first screen; wording in Lua, which needs no build; and the coverage script; nothing like it was found in either of the others.

# THE TWO MODS SIDE BY SIDE

Ours and mata's, read on 21 December 2026 with the same measure: what a player hears, how evenly, and how it is built. What differs only because Bright Nights has Lua and Dark Days Ahead has not is left out.

**What a player hears**

- **Reach**: mata's is far ahead. Making a world and a character, crafting with everything a recipe asks, work on vehicles, zones, armour, missions, aiming, computers and dying all speak there. The morale screen is the one screen found that speaks here and not there.
- **A row**: Shane's inventory row is the best of the two: name, how many are marked, why it cannot be chosen, open or closed. Ours has the position and the heading above it. Together that is P2.
- **A place**: the map cursor there gives the distance first and the name last; here the name comes first, which players there asked for too. But there both axes are said, "3 north, 2 east", and here one direction, which hides the two. For a list one direction is enough, since the game does the walking. **For a cursor, which is moved step by step, both axes are right.** grzezlo does the same.
- **Noise**: there almost every screen explains itself each time it opens, with its keys; the map gives a lesson about the size of a tile first. Here opening is short. Keep ours; a key that is worth knowing is said once, on request.
- **Creatures**: there the wound and whether it sees you are said on the cursor and in the list. Here only the attitude. Take both over; the game has the words for them.
- **Evenness**: neither. There "can see to your current location" and "sees you" mean the same, and directions are a word on their own on one screen and part of the sentence on another. Here it is the list under "One voice".

**How it is built**

- **Where a sentence is made**: there 172 calls in 57 files of the game, and each decides for itself whether it interrupts: 165 say yes. Here in a layer of its own, but every module builds its sentences again.
- **What was said last**: there 35 separate variables remember it, one or more per screen. Here one variable holds the screen on top, and one comparison says what changed. Ours is the better base.
- **Repeat**: there 25 screens register the key one by one, and the others stay silent. Here it is missing.
- **Keys in sentences**: there some hundred texts name a key as it is by default, so they are wrong for whoever changes it. Here the game is asked for the key.
- **Translation**: there every sentence goes through the game's translation. Here all wording is fixed English, a gap: the game itself can be played in other languages.
- **Tests**: there 34 cases, nearly all on Shane's parts; what is spoken from inside the game's own screens is not covered. Here every firing point and every module has its tests.
- **After an update of the game**: there a hand-picked choice of changes every week, and things break. Here one merge, eleven small conflicts, and a script that names the new screens.

**Our own code against our own rules.** Measured on the same day; this is the work list of the step "One voice":

- `data/access/main.lua` has 22 handlers, 20 of which are the same loop, and 36 lines that clear what was on screen. That is one table: which hook goes to which module.
- The words for a place, a level and a group are written out in two or three modules each.
- Written for later and never used: speaking without braille, braille without speech, two different texts, silence, and seven queries about a square. Remove them.
- Distances and limits stand in the code. They belong in one data file.
- There is more comment than code in the Lua (1324 lines against 1265). A comment says what the code cannot; the reasons for a design go here.

# HOW WE BUILD

- **Close to the game.** Its own screens, keys, words, lists and functions first; ask it, do not work it out again. A list of our own only where the game has none.
- **As general as possible.** One rule at the place every case passes through; never an exception per screen. A row of exceptions means that the rule is wrong.
- **Modular, one subject per file**, and driven by data: which hook goes to which module, distances, limits and words are tables, not code.
- **Little code**: KISS, lean, DRY, YAGNI. Nothing for later, nothing for show, no safety nets. It fails hard at the place of the fault. The one exception is the border with the game: a fault in our Lua is reported and never takes the game down.
- **Tests hold the rules.** The order of a row, the words for a place and the one line per file of upstream's are asserted, not agreed on.
- What is taken from someone else meets the same rules, or only the idea is taken.

# HOW IT SPEAKS

Every spoken line is judged against this. The five failures come from reports by blind players of Dark Days Ahead (its issues 55436, 62075 and 65577 and pull request 72344).

- **F1 — Two things at once**: the list read through the description of the selected row.
- **F2 — The selected row is not said.**
- **F3 — A mechanic that works and is never said**: creatures seen by infrared.
- **F4 — Noise first**: key hints before the content.
- **F5 — No end to it**: a recipe list that never stops.

**No wording of ours is settled.** The owner finds the layer clunky as it was; what interested her were the systems under it. Where another fork says something better or more evenly, its form replaces ours, with credit. What stays is underneath: the firing points, the map memory, wording apart from the game, the tests.

The rules:

- **P1 — In layers.** An overview, a list with one row per key, one row in full. The player chooses the depth.
- **P2 — The name first**, then state, then where it is, then the position in the list. Always in that order, on every screen.
- **P3 — Distance and compass direction**, never coordinates. In a list one of eight directions; at a cursor both axes, "3 north, 2 east", because it is moved in steps.
- **P4 — Grouped by kind, then by distance**: enemies, people, animals, things, terrain.
- **P5 — Silence means nothing is there.** The end of a list is silent too.
- **P6 — One collector for what can be sensed**; a new sense registers itself.
- **P7 — A key gets one answer, and it replaces the one before.** Everything said between two moments that the game waits for a key is one utterance, in the order it happened. The first utterance after a key cancels what was still being said. **Not built.** Today every line is queued on its own, and in NVDA's sleep mode, which the layer needs, a key does not stop speech by itself (read in both sources, not measured). So whoever walks quickly through a list hears every row they passed. Braille suffers more: a message replaces the previous one there, so of five lines only the last can be read.
- **P8 — Nothing is dropped in silence.** Equal lines within one utterance become one with a count. No suppression by time.
- **P9 — What was cut off can be had again.** Repeat the last utterance, and page back through the ones before it, on every screen. NVDA's own means for this do not work in sleep mode. This is due in the same step as P7, because P7 cuts things off.
- **P10 — A key that changes something says what it did**, also when the screen only redraws. A value says the new value and what follows from it: "strength 10, 4 points left".
- **P11 — Long text is a list of sentences**: the first is read, the arrows walk on, a key reads it all.
- **P12 — A tab says its name, its number of rows and the row it is on**, not its content.
- **P13 — State is never only a colour.** The game's own functions give a word and a colour together (`get_hunger_description`, `get_pain_description` and their family); the colour says whether it is worth mentioning, the word is what is said.

**One voice.** Every sentence is made by one of five shared functions, and a module only fills them in. The agreements are grzezlo's (`ACCESS_TODO.md`, "Interaction conventions"), except where noted:

- **Opening** a list: its name, how many rows, then the row. "Inventory, 12 entries. Pocket knife, 1 of 12."
- **A row**: as in P2. "Zombie, hostile, 5 north, 1 of 2." The position stays, against grzezlo's choice, because it also says that the list wrapped; it is last, so the next key cuts it off first.
- **A place**: as in P3, in small letters, a level after it: "3 southeast, 1 level down". Her own square is "here". On the map the unit is said, "5 tiles south".
- **A changed value or state**: P10.
- **A question**: what it is about, then the keys that answer it, only on arrival.

**Where the layer breaks this now**, read from what its tests expect. This is the work list of the step "One voice":

- Her own square is "here" in one list and "you are here" in two others.
- Directions are "southeast" in most places and "South West" in the advanced inventory.
- "Unavailable" comes after the position, "hostile" before it.
- Capitals and phrases of the game's drawing come through: "MAIN MENU", "Fatigue Morale Cap 50", "Unbound globally!".
- "Space: north 4, east open, south blocked, west 1." is a formula to decode, and stands as a row in a list of doors.
- "Accessibility on.", "Accessibility ready." and "World." say nothing about what the player can do now.
- A description goes out as a burst of separate lines, where P11 asks for a list.
- Every module builds its own sentences. That is the cause; the points above are what it leads to.

# FIXED CONSTRAINTS

- **The game's own screens, keys and order.** Speak a screen rather than build one beside it. The layer owns one screen, the list behind F9 and F11, because no screen of the game answers that question. Never a command for something the game already has a key for.
- **Every change in a file of upstream's is one call into a file of ours.** The full list is under "Fork maintenance" in the architecture file. New files cannot conflict.
- **C++ connects, Lua decides.** What is said, and how, is in `data/access`; it needs a restart and no build.
- **Speech and braille carry the same text.** No sounds, no 3D audio.
- **From the first screen**, not from the first world. That is why the layer is not a mod: a mod lives and dies with a world.
- **NVDA on Windows only.** Elsewhere the speech compiles to nothing.
- **The tiles build**, with the text display as setting: only that has sound, and the keys were tested on it.
- **The key budget.** The letters, digits and signs are taken; of the F-row the game uses F12, we use F9 and F11. A command without a key can still be reached through the action menu on Enter. A new key only for what is pressed dozens of times in a session, and only when she asks. The keyboard has no numpad; no Alt plus letter.
- **Nothing is offered upstream unless she writes it herself.** Their rules: a person writes the summary, or the pull request is closed without warning; AI help is disclosed, with an `Assisted-by:` trailer on each commit. Their automation marks such pull requests since November 2026.
- **The standard mod list stays small**: what is on must give a blind player something, and pictures do not.

# WHAT v0.14.0 GIVES US

Read in the source on 21 December 2026. Each is named again in the phase that uses it.

- **Recording and replaying keys**, and one function through which every key enters: the base of the bridge.
- **Walking to a chosen spot is a function now**, `route_next_to` in `src/travel/travel_destination.h`. The game uses it behind its own key T, at the look cursor and in the list of things in view, and the layer never says that this key exists. For the F9 list it takes one small binding of ours.
- **Automatic walking knows more**: remembered stairs within 80 squares, and closed doors on the way.
- **Building in Lua**: constructions, their groups, skills and requirements, and a hook when one is finished or fails.
- **Perks and scenarios in Lua**, so the text of both can be asked for instead of read off a screen.
- **Game options can be read in Lua** (`gapi.get_option_bool` and its family), so the layer can follow a setting. Setting one is not possible.
- **More to ask about the body**: vitamins, what is held, whether something hinders walking, whether she can act; and the weather, and the number of kills.
- **Aiming can begin at the nearest creature** (option `RETARGET_MODE`, value `CLOSEST`; the game's own default is the last target).
- **A quieter log**: several messages that repeated without meaning are gone.
- **Steadier tests**: the game rolls its dice the same way each time, and the tests that failed by chance were repaired, the smoker zombie among them. When some twenty runs in a row need no second attempt, our own retry of failed tests can go, and with it one file of upstream's that we change.

# MODS

- Upstream ships a growing number of mods with the game, off unless chosen: 49 in June 2025, 59 in December 2025, 77 on 21 December 2026, and ten more from a list that is fetched while packaging (`data/mods/external.json`). Twelve are on by default there, eight in our list. Since May 2026 the number has stood still.
- **What they bring that the layer does not speak is small.** Nineteen contain Lua. Those that open windows of their own use the game's ordinary menu, which already speaks; two places ask for typed text, which is phase 5. Counted with a search for `UiList`, `QueryPopup` and `PopupInputStr` in `data/mods`. After each merge: count again.
- **The owner plays with many mods, so every test is run twice**: with our standard list, and with a full one. The full one is the list she had on in August: `exotic_ammo`, `aftershock`, `crt_expansion`, `DinoMod`, `civilians`, `Arcana`, `MagicalNights`, with Cata++ and MST Extra from the fetched list. The patches between Arcana and the others no longer exist; upstream took them into Arcana.
- Mods mostly add length: more recipes, professions, spells and traits. A list that is bearable without mods and not with them does not meet F5. Filtering and typing decide that, not wording.
- Her own list and the mods she installed by hand were only on her computer and are gone. The published build of 30 September holds all 76 shipped mods and eight from the fetched list, but not her settings.

# THE BRIDGE

A session operates the real game and reads what the layer says. It is the first thing built, because everything after it is tested with it.

- **What upstream already gives.** All keys enter through one function, `input_manager::get_input_event` in `src/input.cpp`. Since 14 December (in v0.14.0) `--record <folder>` stores a session and `--replay <folder>` plays it again, with `--world` and `--seed` beside it; `docs/en/dev/workflow/replay.md`. A replay stops as soon as the turn or the dice differ, so it repeats a fault exactly but cannot explore.
- **What we add.** One call in that function, into `src/bridge.cpp` of ours: it takes the next key from a folder when the bridge is on, and a speech sink writes every utterance there with a number. The moment the game asks for the next key is the end of the answer, so a question is one key and the reply is everything said since. The same call is where P7 needs to know that a key arrived and that the game is waiting: one line in upstream's file serves both.
- **Off by default**, on through an environment variable, so `src/main.cpp` stays untouched. Its own user folder, never her saves.
- **Without a window**: `SDL_VIDEO_DRIVER=offscreen`, as upstream does for its tests. Then the game takes neither her focus nor her keys. Assumed to work for the game itself; try this first, because it decides how pleasant the bridge is.
- **A run that finds a fault is kept as a recording**, and becomes a test when it is short. A recording ends its use at the next release.
- **scarf005's branch `feat/mcp-tools`** lets an AI play the game through that separate client. It is 903 lines on top of the whole split and cannot be taken over on its own. Two ideas are worth it: a command names the screen it was meant for and is refused when another one is open, and the game reports when a command is finished.
- **No map of the world files.** The world is made anew for every game, so there is nothing to read beforehand. The coverage script is the map here: which screens exist, which commands they have, and which are silent.

# DONE

Built and tested by machine. What she has judged is in the last line.

- **Before a world**: the opening screen with its lists; the keybindings screen, where a key can be changed by ear; the wait while loading, announced before and after.
- **Everywhere**: every ordinary menu, including the action menu with all commands; every question that blocks the game; the game's own error screen; the message log as it happens; "where?" after a verb; one word when the world has the keyboard again.
- **Things**: every inventory screen, with where an item is and why it cannot be chosen; the advanced inventory as a pair of places.
- **The place**: a step names new ground, a refused step names what stopped it. F9: the place and its size, whether it is dark, how far the room goes, which side is unexplored, and every known way out. F11: the kinds of place seen on the map and where the nearest one is. The look cursor, the list of things and creatures in view, the full description, and the map with its search and its travel key.
- **The body**: the morale screen.
- **Under it**: tests in Lua that need no build, a recorder instead of speech in every test, and the coverage script with its baseline.
- **Judged by her**: the systems are good, the whole feels clunky. No wording is fixed.

# THE PLAN

The order is the order of work, and hers is the deciding vote. A phase is finished when the session has done the milestone through the bridge, with both mod lists, and she finds the result pleasant to listen to.

**The bridge** — see above. *Milestone: the session starts a new game, walks to a door and reads back every word that was said.*

**Speech that answers the key** — P7, P8 and P9 together, in C++, so every Lua module profits without a change. `tts::output` collects; the bridge's call in `get_input_event` sends. Two things must go out at once and not wait for a key: the word before loading, and an error report. *Milestone: ten rows further in a list in one second, and only the tenth is heard, in speech and in braille.*

**One voice** — first the code, in a commit of its own: one table of hooks, one place for shared words, the unused parts out, limits into data. Then the five shared functions, every module through them, and all wording through the game's translation. The two work lists are above. *Milestone: the bridge walks through every screen that speaks, and no two say the same thing in different ways; a test holds the order of a row and the words for a place.*

**Phase 3 — Choosing and letting walk.** *Milestone: from the shelter to a named building on the map, in through its door, through every room and to the stairs, without one step by hand.* This comes first of the phases, because it is how the owner plays every game: she chooses where to go and dislikes finding the way herself. All the screens speak already. What is new:

- **Enter on a row of the F9 list walks there**, through `route_next_to` and `Character::set_destination`. Choosing and letting walk is how she plays. At the look cursor and in the list of things in view the game's own key T already does it; the layer only has to say so, once, on opening.
- **Enter on the row that says which side is unexplored** walks to the nearest known and reachable square at the edge of what she has seen on that side. Doing that again and again explores a building. It uses only what she knows, so the layer still reveals nothing. Find out first whether the game's route function goes over remembered squares that are out of sight; it does for stairs.
- **Enter on a kind of place** puts the map cursor on the nearest one, after which the game's own travel key works.
- Since v0.14.0 the game itself offers to walk to remembered stairs within 80 squares when the stairs key is pressed elsewhere, and automatic walking goes through closed doors. Use that; do not rebuild it.
- **What the walk itself says** (grzezlo's stage 08A): at the start the goal, the distance and the number of steps; nothing on the way; at the end "arrived", or where it stopped, why, and how far it still is. The reason for stopping always gets through (mata has that too), because it is usually an enemy.
- **More to choose from.** In mata's fork the list of what is in view also holds furniture and terrain, each with the travel key, because Dark Days Ahead has that tab. Bright Nights has only things and creatures, so a cupboard or a bed cannot be chosen there. Our F9 list can hold them, below the ways out, once per kind with the nearest one.
- **F11 with her own marks**: grzezlo's list of known places starts with the mission target, her own notes and the camps, and joins what lies on the same spot. Ours lists kinds of place; put those three above them.

**Phase 5 — Typing.** *Milestone: a filter, a search term and a name are typed, with every letter heard, also a deleted one.* All of it goes through `string_input_popup`, used all over the game; one firing point there. First find out whether NVDA in sleep mode still says typed letters itself; otherwise everything is heard twice.

**Phase 6 — Beginning deliberately.** *Milestone: a chosen world and a chosen character, with the scenario's own text.* A fresh download has no world, so the first choice a player makes now leads to a silent screen.

- The world first: `src/worldfactory.cpp`, four contexts, no ordinary menu anywhere. Then `src/newcharacter.cpp`, eight contexts, nine tabs.
- Both other forks have built these screens; read their wording before writing ours. grzezlo's stages 20 and 21 have the agreements, mata's thread has what went wrong in use.
- What players reported there, and what must therefore be right from the start: whether a row is chosen is said before its description; the name of the menu is not repeated at every row; rolling again reads the new character; a profession says what it starts with, in skills and things; the summary at the end can be walked through; the choice of a starting place speaks.
- Descriptions are P11. Points are P10.
- Lua can now ask for the scenario (`feat(lua)`, pull request 10722), which may save a firing point.

**Phase 4 — Her own body.** *Milestone: bleeding, hunger, cold and load are known before they kill, and can be asked at any time.* First the character sheet on `@` (`src/character_display.cpp`), which is silent. Then one command that names only what is wrong, and whether an enemy sees her; it must also answer during a long activity, where the main loop does not run. Source: P13.

**Phase 7 — Fighting at range.** *Milestone: a target is chosen, the shot fired and the result known.* Context `TARGET` in `src/ranged.cpp`, which already has keys for the next and previous target. Upstream reworked aiming in December 2026. Put `RETARGET_MODE` on `CLOSEST` in the settings the package ships.

**Phase 8 — Other people.** *Milestone: a conversation, a trade and a mission.* Conversations have hooks already and need no C++. Then trade and missions.

**Phase 9 — Making things.** *Milestone: one thing crafted, one thing built, one part put on a vehicle.*

- Building: upstream gave Lua the constructions, their groups and requirements, and a hook when one is finished (pull request 11308). That answers our own request 8828, so no binding of ours is needed. Zones can cover several categories since December; look at that screen again before planning it.
- Crafting is the deepest and most expensive: no ordinary menu, no hook while browsing.
- Vehicles: turn the question round, from "what fits here" to "what can I add, and where". `requirement_data:list_missing` already says why not. The parts themselves are still not in Lua; our request 8827 is open and unanswered.

**Phase 11 — Driving.** *Milestone: a car is driven to a place on the map without hitting anything.* This was missing from the plan, and both other forks found it necessary: without a car most of the world is out of reach. Automatic driving over the map exists in the game. For driving by hand: speed, heading, and the first obstacle on the path.

**Phase 12 — The rest of the character.** Bionics, mutations, spells, martial arts, perks, reading, and the screens for computers and for death. None was in the plan. Take them in the order in which the bridge meets them, and look up in both other forks what they say there.

**Phase 10 — A place something depends on.** *Milestone: a follower is sent on one errand, and what comes back changes what she can do.* Her idea, and the only part that adds to the game instead of reading it. The old brief has the full design; it stays last. Ports of survivor camps from Dark Days Ahead since then are places on the map, not the camp system.

Beside the phases:

- **The scores screen, options, safe mode and automatic pick-up managers, and the tutorial** are silent or untested and belong to no phase. The bridge says which hinder a player.
- **Before the fork goes on a list**: a description of what it does and does not do, the keys, which mods are on, the credits, and that it is a changed program. Six standard settings and the NVDA library already travel with the package.
- **An own key that stays silent** sounds like a dead key. The bridge sees it: a key without an utterance is a finding.

# WORKING ON IT

- **The source settles it, not this file.** Read the function before calling it, and correct the name here when it moved.
- **Tests are the owner's memory.** She reads no code, so say in a sentence what each new test holds.
- **Never ask her to try a list of things**, and never what is on the screen. Look at the screen yourself with `radix_screen`.
- Lua logic is tested in Lua, without a build. C++ is tested where the two meet.
- Upstream's own tests fail now and then. Read which one failed before suspecting us.
- Diagnose silence with `config/debug.log` first, then with a temporary mark at each step of the chain.
- A finished step becomes one line under "Done", and the next one moves to "Now". Commit; the fork's `main` is the memory.

# NOW

1. The first build after the merge, here and on GitHub: read the outcome and repair what it finds.
2. **The bridge**, beginning with the question whether the game runs without a window.
3. **Speech that answers the key**, then one voice, then phase 3: choosing and letting walk.

Nothing here waits for the owner. Known and left alone until she asks: the eight squares around her have no command of their own; a door remembered from a part of a building that is not loaded is missing from the F9 list; a bar door carries no door flag in the game's data and is missed.
