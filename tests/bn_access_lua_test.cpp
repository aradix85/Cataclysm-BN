#include "catalua/catalua_impl.h"
#include "catalua_sol.h"
#include "catch/catch.hpp"
#include "filesystem.h"

#include <algorithm>
#include <string>
#include <vector>

// Runs every *_test.lua the layer has, each in a Lua state of its own. A new
// script is found by its name and costs no build.

namespace {

const std::string script_dir = "tests/lua/bn_access";

} // namespace

TEST_CASE("bn_access_lua_scripts", "[lua]") {
    std::vector<std::string> scripts = get_files_from_path("_test.lua", script_dir, false, true);
    std::ranges::sort(scripts);

    REQUIRE(!scripts.empty());

    for (const std::string& script : scripts) {
        INFO(script);

        sol::state lua = make_lua_state();

        run_lua_script(lua, script_dir + "/check.lua");
        sol::table check = lua["check"];

        try {
            run_lua_script(lua, script);
        } catch (const std::exception& err) {
            INFO(err.what());
            FAIL_CHECK("script did not run to the end");
            continue;
        }

        CHECK(check["count"].get<int>() > 0);

        std::string report;
        sol::table failures = check["failures"];
        for (size_t i = 1; i <= failures.size(); i++) {
            report += "\n  " + failures[i].get<std::string>();
        }
        INFO(report);
        CHECK(report.empty());
    }
}

// A mistake in the syntax of the layer would only be heard as silence.
TEST_CASE("bn_access_scripts_parse", "[lua]") {
    sol::state lua = make_lua_state();

    const std::vector<std::string> scripts = get_files_from_path(
        ".lua", "data/access", /*recursive_search=*/true, /*match_extension=*/true);
    REQUIRE(scripts.size() > 1);

    for (const std::string& script : scripts) {
        INFO(script);
        sol::load_result loaded = lua.load_file(script);
        const bool valid = loaded.valid();
        if (!valid) {
            const sol::error err = loaded;
            INFO(err.what());
            CHECK(valid);
        } else {
            CHECK(valid);
        }
    }
}
