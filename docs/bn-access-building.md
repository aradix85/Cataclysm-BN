# BN-access — building, testing, running

Reference for `CLAUDE.md`: read it when you build, test or start the game. Times were measured on the owner's laptop between August and October 2026, before the merge with v0.14.0.

## Building on Windows

- **`build-scripts\bn_access_build.cmd [configure|compile]`**, both without an argument. Its settings are those of upstream's own Windows job in `.github/workflows/build.yml`; compare the two after a merge. Start it in the background, from a shell set to below normal priority.
- **What it needs**, installed on 21 December 2026: Visual Studio Build Tools; vcpkg in `C:\vcpkg`, a short path because static builds break on long ones; **ccache 4.9 in `C:\Tools\ccache-4.9`**, from its GitHub release and with the checksum that upstream names in `build.yml`. Do not update ccache: with 4.13 the tests do not compile (upstream's own note, error C1010).
- **The shaders are made on GitHub.** `data/shaders` holds the 54 files from upstream's artifact `generated-shaders-windows-tiles-x64-msvc`, outside git. After a merge that touches `src/shaders`, fetch them again; without them configuring stops.
- vcpkg keeps built libraries in `%LOCALAPPDATA%\vcpkg\archives`, so configuring again is quick as long as compiler and versions stay the same.
- No `/arch:AVX2`: it refuses to start on an older processor, and then the build here is not the one that is published.
- **Never add `/GL` or `/LTCG`.** Whole-program optimisation moves code generation to the linker, where upstream's guard against an MSVC crash in the Lua binding sources does not reach. The link then dies in `catalua_bindings_creature.cpp`. It gained nothing that was ever measured.
- **Precompiled headers stay off for the game library.** Upstream removed them for the same compiler crash, in the files where our bindings go.
- Four jobs at most, from a shell set to below normal priority. The Lua binding sources take gigabytes each; ten at once freezes the laptop.
- `ccache` pays for the second build, not for the one after a flag change or after a merge that moves headers. Its limit is set to 20 GB, because the default of 5 does not hold both binaries.
- Close the game first. Windows locks a running executable, the linker fails, and `cmake --build` returns -1, which a test for "one or more" reads as success. If a change seems to do nothing, check the timestamp of the executable.
- Measured: configure with all dependencies 6.5 minutes, 20 seconds after that; a full compile of both binaries 49 minutes; a build folder of 11 GB. Check the free disk space first.
- A new file under `src/` is picked up by itself. A new file under `tests/` only after configuring again.
- A merge costs seconds, the rebuild after it an hour. Rebuild when a C++ step starts, not because a merge landed. After a merge, check in one pass that every `#include` in our files still resolves.

## Testing

- **Lua logic costs no build.** A `*_test.lua` in `tests/lua/bn_access/` runs by itself through `tests/bn_access_lua_test.cpp`, with `check.equal( actual, expected, label )`. Write a C++ case only for the bridge between the two languages.
- Run from the clone root: `out/build/windows-tiles-sounds-x64-msvc/tests/cata_test-tiles.exe "[lua]"`, about half a minute. The binary needs `test_user_dir` relative to the working directory. The full suite takes 17.5 minutes and belongs on GitHub.
- **The layer is loaded into the world the suite builds.** A case about an idle hook empties that hook's list first with `test_lua_hooks::emptied_hook`. In a test binary speech goes to a recorder, never to NVDA.
- **Upstream's own tests fail now and then**, because they share global state (upstream issue 3146). Read which test failed first. Ours are named after the firing points, plus `tts_test`, `access_layer_test`, `access_zone_test`, `hook_state_cache_test`, `prompt_speech_test` and the `[lua]` cases; those are deterministic. Run a suspect case again before diagnosing it. The known one is the smoker zombie in `tests/effective_dps_test.cpp` (upstream issue 10066).
- A line from sol2 about a C++ exception is a passing test: upstream throws one on purpose.
- A test process that is still alive blocks the next link and the next run. Count the processes first; `WerFault.exe` may hold one.
- **The Lua checker**: generate annotations with the game's `--lua-doc <scratch file> --lua-types lua_annotations.lua`, run the EmmyLua analyser, and give its output to `build-scripts/bn_access_luacheck.py`. Regenerate after every new binding. `unresolved-require` is not a defect: the layer writes path-style requires because it is not a mod.

## Formatting

`build-scripts/fmt.sh` for JSON, Lua and Markdown; C++ as `fmt.sh cpp` with our own files only, because the `astyle` from pip rewrites untouched upstream lines. Upstream formats folders under `src/` with `clang-format`, and since December 2026 everything through native dprint (`just fmt`); check which of the two still applies after the merge. **Never format `CLAUDE.md` or the two `docs/bn-access-*.md` files**: the change disappears in the rewrapping.

## GitHub

- `.github/workflows/bn-access-ci.yml` runs at every push to `main` that changes more than text. It builds Windows, runs the tests in three groups, builds Linux to prove that the speech code still compiles there, reads the Lua, checks that the package can speak, and only then replaces the package in the release `experimental`.
- **Upstream's `build.yml` runs the tests only when `windows-test-groups` is filled in, for a matrix with nothing but Windows.** Otherwise it builds them, runs none, and can publish untested. That is why publishing is a job of ours.
- `bn_access_shard_retry.ts` runs a failed shard once more. `bn_access_package_check.py` fails a package that cannot speak.
- Pass `--repo aradix85/Cataclysm-BN` to every `gh` call: the clone has two remotes.
- A failed download from someone else's server fails the whole run. Read `gh run view <id> --log-failed` before suspecting the fork.

## Running the game

- The working directory must be the clone, or no mod loads.
- `n` then `o` on the opening screen gives a playable character without any choice; loading takes about twenty seconds.
- **A Lua change needs a restart.** `gapi.reload_lua_code` does not reach `data/access`, and hooks add up instead of replacing.
- **`USE_LANG` must be set**: when it is empty the game opens on a language list. `build-data/bn-access/options.json` has the six settings a first run needs, and the package installs it.
- Never write a settings file with a byte order mark: the game drops every setting without a word. Afterwards read the first lines of `config/debug.log`.
- `config/debug.log` is flushed line by line, so it can be read while the game runs. It is the first place to look when something is silent.
- `crash.log` has addresses only; the minidump beside it can be read with `llvm-symbolizer`, against the same build.
- A character exists after a clean save and quit, not before. A world whose folder holds only `.sqlite3` files lists no characters, and that is correct.
- **A world remembers its mods** in `save/<name>/mods.json`. A mod that no longer exists stops the load on the error screen; a mod upstream retired is dropped or replaced in silence through `data/mods/replacements.json`.
- Two copies of the game delete each other's test file and one dies with "Can't write to ./".
