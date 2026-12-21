# BN-access — building, testing, running

Reference for `CLAUDE.md`: read it when you build, test or start the game. Measured on the owner's laptop between August and October 2026, on the fork before the merge with v0.14.0; measure again before quoting a number.

**What is gone.** The project once had a folder `werk\` beside the clone, with a build script, a start script and a settings script. It was never on GitHub and no copy is left. Everything here is what those scripts knew. A script that is needed again goes into `build-scripts/` with the prefix `bn_access_`, so it cannot get lost that way twice.

## Building on Windows

- The flags follow `.github/workflows/build.yml`, what upstream's own CI uses for Windows MSVC: Ninja, `build-scripts/MSVC.cmake` as toolchain, `windows-tiles-sounds-x64-msvc.cmake` as project include, triplet `x64-windows-static`, tiles and sound on, `RelWithDebInfo` with tests. The preset `windows-tiles-sounds-x64-msvc` in `CMakePresets.json` is the starting point. Call `vcvars64.bat` first and set `VCPKG_ROOT`; vcpkg itself has to be cloned again, on a short path such as `C:\vcpkg`, because its static builds break on long ones.
- Optimisation: `/Oi /O2 /Ob2 /DNDEBUG /arch:AVX2`, for a local build only. `/arch:AVX2` refuses to start on an older processor, so it never goes into a build for others.
- **Never add `/GL` or `/LTCG`.** Whole-program optimisation moves code generation to the linker, where upstream's guard against an MSVC crash in the Lua binding sources does not reach. The link then dies in `catalua_bindings_creature.cpp`. It gained nothing that was ever measured.
- **Precompiled headers stay off for the game library.** Upstream removed them for the same compiler crash, in the files where our bindings go.
- Four jobs at most, from a shell set to below normal priority. The Lua binding sources take gigabytes each; ten at once freezes the laptop.
- `ccache` pays for the second build, not for the one after a flag change or after a merge that moves headers. Read its size limit before a long rebuild: 20 GB holds both binaries, the 5 GB default does not.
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

- The three workflows are removed from `main`. `git show 29192b0c2f^:.github/workflows/bn-access-ci.yml` gives the build, and the same for `bn-access-retry.yml` and `bn-access-upstream-merge.yml`.
- What the build did: every push to `main` built Windows and Linux, ran the full suite, and put the Windows package in the rolling release `experimental`. It needs `permissions: contents: write`, every matrix entry must produce a package, and the registry mods must be bundled or the Deno setup fails while cleaning up.
- `bn_access_shard_retry.ts` runs a failed shard once more. `bn_access_package_check.py` fails a package that cannot speak.
- Upstream has built tiles and curses together since December 2026, so `build.yml` has other jobs and inputs than our workflow expects.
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
