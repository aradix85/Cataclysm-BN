# BN-access — building, testing, running

Reference for `CLAUDE.md`: read it when you build, test or start the game. Times were measured on the owner's laptop, on the date given.

## Building on Windows

- **`build-scripts\bn_access_build.cmd [configure|compile]`**, both without an argument. Its settings are those of upstream's own Windows job in `.github/workflows/build.yml`. Start it from a shell set to below normal priority.
- **What it needs**, installed on 21 December 2026: Visual Studio Build Tools; vcpkg in `C:\vcpkg`, a short path because static builds break on long ones; **ccache 4.9 in `C:\Tools\ccache-4.9`**, from its GitHub release and with the checksum that upstream names in `build.yml`. Do not update ccache: with 4.13 the tests do not compile (upstream's own note, error C1010).
- **The shaders are made on GitHub.** `data/shaders` holds the 54 files from upstream's artifact `generated-shaders-windows-tiles-x64-msvc`, outside git. After a merge that touches `src/shaders`, fetch them again; without them configuring stops.
- vcpkg keeps built libraries in `%LOCALAPPDATA%\vcpkg\archives`, so configuring again is quick as long as compiler and versions stay the same.
- No `/arch:AVX2`: it refuses to start on an older processor, and then the build here is not the one that is published.
- **Never add `/GL` or `/LTCG`.** Whole-program optimisation moves code generation to the linker, where upstream's guard against an MSVC crash in the Lua binding sources does not reach. The link then dies in `catalua_bindings_creature.cpp`. It gained nothing that was ever measured.
- **Precompiled headers stay off for the game library.** Upstream removed them for the same compiler crash, in the files where our bindings go.
- Four jobs at most. The Lua binding sources take gigabytes each; ten at once freezes the laptop.
- `ccache` pays for the second build of the same source, not for the one after a flag change or after a merge that changes a common header. Measured 21 December 2026: the merge changed `src/magic/magic.h`, which 444 objects include, and the rebuild had 0 hits in 1028 compilations. `ninja -t deps` in the build folder counts who includes a header. Its limit is set to 20 GB, because the default of 5 does not hold both binaries.
- Close the game first. Windows locks a running executable, the linker fails, and `cmake --build` returns -1, which a test for "one or more" reads as success. If a change seems to do nothing, check the timestamp of the executable.
- **The script's exit code is 0 also when ninja failed** (twice on 22 December 2026). Look in its output for `FAILED` and `error`, and check that both executables exist with a new time. A file made while a build runs is not in that build.
- Measured on 21 December 2026, with vcpkg and ccache installed fresh: configure with all dependencies 16.7 minutes, 20 seconds after that; a full compile of both binaries 51 minutes; a rebuild after a change in our own files 4.4 minutes; a build folder of 11 GB. Check the free disk space first.
- A new file under `src/` is picked up by itself. A new file under `tests/` only after configuring again.
- A merge costs seconds, the rebuild after it an hour. Rebuild when a C++ step starts, not because a merge landed.

## Testing

- **Lua logic costs no build.** A `*_test.lua` in `tests/lua/bn_access/` runs by itself through `tests/bn_access_lua_test.cpp`.
- Run from the clone root: `out/build/windows-tiles-sounds-x64-msvc/tests/cata_test-tiles.exe "[lua]"`: 208 cases on 21 December 2026, under five minutes in two halves at once (`--list-test-names-only "[lua]"`, every other name in a file for `-f`, each half with its own `--user-dir`). The binary needs `test_user_dir` relative to the working directory. The full suite takes 17.5 minutes and belongs on GitHub.
- **The test binary empties its user folder before it starts** (`--user-dir`, default `test_user_dir`, `tests/test_main.cpp`): never point it at the clone or a folder that matters. Mods it should load go in `data/mods` for the run, named with `--mods=`.
- **The layer is loaded into the world the suite builds.** A case about an idle hook empties that hook's list first with `test_lua_hooks::emptied_hook`. In a test binary speech goes to a recorder, never to NVDA.
- **Upstream's own tests fail now and then**, because they share global state (upstream issue 3146). Read which test failed first. Ours are named after the firing points, plus `tts_test`, `access_layer_test`, `access_zone_test`, `hook_state_cache_test` and `bn_access_lua_test`; those are deterministic. Run a suspect case again before diagnosing it. The known ones are the smoker zombie in `tests/effective_dps_test.cpp` (upstream issue 10066), and `gives_a_postprocess_hook_the_same_numbers_on_either_path` in `tests/map_test.cpp`, which failed once in the whole `[lua]` run of 22 December 2026 and passed alone and with its own file.
- A line from sol2 about a C++ exception is a passing test: upstream throws one on purpose.
- A test process that is still alive blocks the next link and the next run. Count the processes first; `WerFault.exe` may hold one.
- **The Lua checker**: generate annotations with the game's `--lua-doc <scratch file> --lua-types lua_annotations.lua`, run the EmmyLua analyser, and give its output to `build-scripts/bn_access_luacheck.py`. Regenerate after every new binding. `unresolved-require` is not a defect: the layer writes path-style requires because it is not a mod.

## Formatting

`build-scripts/fmt.sh` for JSON, Lua and Markdown; C++ as `fmt.sh cpp` with our own files only, because the `astyle` from pip rewrites untouched upstream lines. Upstream formats folders under `src/` with `clang-format`, and since December 2026 everything through native dprint (`just fmt`); check which of the two still applies after the merge. **Never format `CLAUDE.md` or the two `docs/bn-access-*.md` files**: the change disappears in the rewrapping.

## GitHub

- `.github/workflows/bn-access-ci.yml` runs at every push to `main` that changes more than text. It builds Windows, runs the tests in three groups, builds Linux to prove that the speech code still compiles there, reads the Lua, checks that the package can speak, and only then replaces the package in the release `experimental`.
- **Upstream's `build.yml` runs the tests only when `windows-test-groups` is filled in, for a matrix with nothing but Windows.** Otherwise it builds them, runs none, and can publish untested. That is why publishing is a job of ours.
- `bn_access_shard_retry.ts` runs a failed shard once more. `bn_access_package_check.py` fails a package that cannot speak.
- GitHub has disabled the workflows on the fork (seen 21 December 2026). They run again only after the owner presses the re-enable button on the fork's Actions page. On 22 December 2026 the newest run was of 5 October, and the release `experimental` still held the build of 30 September.
- A failed download from someone else's server fails the whole run. Read `gh run view <id> --log-failed` before suspecting the fork.

## Running the game

- The working directory must be the clone, or no mod loads.
- **Without a window**: `SDL_VIDEO_DRIVER=offscreen` plus `--userdir <folder>\` starts the game with no window and settings of its own; it falls back to software rendering ("Couldn't get window handle") and reaches "Lua online" (measured 21 December 2026). Copy `build-data/bn-access/options.json` into that folder's `config` first.
- **For the bridge**: radix_process with `outside=true`, in the clone, runs `uv run --directory tools/bn_access_bridge python -m bn_access_bridge.start`, with game options after it if needed (`--world`, `--record`, `--replay`). It writes the settings into `out/bridge-user` and starts the game without a window and with NVDA silent; on 22 December 2026 it listened before the first `observe` was sent. Stop it by stopping that process. To read along while she plays, her own game needs only `BN_ACCESS_BRIDGE` set to the port in `bridge.toml`: with a window and with NVDA speaking.
- `n` then `o` on the opening screen gives a playable character without any choice; loading takes about twenty seconds.
- **A Lua change needs a restart.** `gapi.reload_lua_code` does not reach `data/access`, and hooks add up instead of replacing.
- **`USE_LANG` must be set**: when it is empty the game opens on a language list. `build-data/bn-access/options.json` has the six settings a first run needs, and the package installs it.
- Never write a settings file with a byte order mark: the game drops every setting without a word. Afterwards read the first lines of `config/debug.log`.
- `config/debug.log` is flushed line by line, so it can be read while the game runs. It is the first place to look when something is silent; then put a temporary mark at each step of the chain.
- `crash.log` has addresses only; the minidump beside it can be read with `llvm-symbolizer`, against the same build.
- A character exists after a clean save and quit, not before. A world whose folder holds only `.sqlite3` files lists no characters, and that is correct.
- **Mods come from three places.** In the game: `data/mods`, 68 mods of which 5 obsolete. Bundled with a release: `data/mods/external.json`, 10 registry mods that `build-scripts/bundle-registry-mods.ts` fetches when packaging; a local build does not have them. Separately: the rest of the registry, `https://mods.cataclysmbn.org/generated/mods.json`, 93 live entries on 21 December 2026; the game cannot fetch them itself. `build-scripts/bn_access_mods.py --update` puts the bundled ones in the user mods folder `mods/`, with every registry id given after it, and without `--update` says which are behind. Upstream removed its migration scripts for old mods on 12 December 2026: whether a mod still loads is measured by loading it. Copy the registry mods into `data/mods` for the run, start the test binary with `--mods=` and one quick case, and remove the copies. It counts plural spelling (`str_sp`) as an error, which only test mode checks (`src/translations.cpp`): Cata++ has 9 such lines and MST Extra 1. Measured 21 December 2026: the heavy list loads, except Fallout New England Combined, whose sewage plant roof uses `|`, `2` and `3`, which upstream removed from `roof_palette` on 20 December; it also names the addiction `alchohol` and the trait `hair_brown_short`. It stays off the owner's list until it loads. A new world starts with `config/default_mods.json`, else with `data/mods/default.json`.
- **A world remembers its mods** in `save/<name>/mods.json`. A mod that no longer exists stops the load on the error screen; a mod upstream retired is dropped or replaced in silence through `data/mods/replacements.json`.
- Two copies of the game delete each other's test file and one dies with "Can't write to ./".
