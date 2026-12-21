#include "catalua/catalua_impl.h"
#include "catalua_sol.h"
#include "catch/catch.hpp"
#include "tts.h"

#include <memory>
#include <string>
#include <vector>

TEST_CASE("tts_lua_speech_reaches_the_sink", "[lua][tts]") {
    auto recorder = std::make_unique<tts::recording_sink>();
    const tts::recording_sink* heard = recorder.get();
    std::unique_ptr<tts::sink> previous = tts::set(std::move(recorder));

    sol::state lua = make_lua_state();
    lua.script(R"(gapi.speak("three zombies"))");

    CHECK(heard->said() == std::vector<std::string>{"three zombies"});
    tts::set(std::move(previous));
}
