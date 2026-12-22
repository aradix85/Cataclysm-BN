#include "access_bridge.h"
#include "catch/catch.hpp"
#include "input.h"
#include "tts.h"

#include <functional>
#include <memory>
#include <string>
#include <vector>

// The seam with the bridge on, driven by a stand-in for the platform's read. The
// stand-in answers as the tiles build does when nothing is typed: an error
// for a read that does not wait, a timeout for one that does.

namespace {

struct fake_game {
    fake_game() {
        // The key names, as input_test loads them.
        inp_mngr.init();
    }

    std::vector<std::string> answers;
    int reads = 0;
    /** Called at each read, to act as the client does while the game waits. */
    std::function<void(int)> at_read = [](int) {};

    auto read() -> input_event {
        at_read(++reads);
        return inp_mngr.get_timeout() == 0 ? input_event() : input_event(0, input_event_t::timeout);
    }

    auto pass() -> input_event {
        return access_bridge::pass([this] { return read(); });
    }

    auto send(const std::string& line) -> void {
        access_bridge::submit(line, [this](const std::string& answer) {
            answers.push_back(answer);
        });
    }
};

/** Puts the bridge's way out for speech in place for one test. */
struct bridge_speech {
    std::unique_ptr<tts::sink> previous = tts::set(access_bridge::make_sink());
    ~bridge_speech() { tts::set(std::move(previous)); }
};

} // namespace

TEST_CASE("access_bridge_hands_keys_over_and_answers_when_the_game_waits", "[access_bridge]") {
    const bridge_speech speech;
    fake_game game;
    inp_mngr.set_timeout(-1);
    game.send(R"({"id":1,"method":"press","params":{"keys":["j","k"]}})");

    CHECK(game.pass().get_first_input() == 'j');
    tts::output("walked");
    CHECK(game.pass().get_first_input() == 'k');
    CHECK(game.answers.empty());

    // No key is left and the game waits: the press is answered with what was
    // said, and the client's next key ends the wait.
    game.at_read = [&](const int reads) {
        if (reads == 3) { game.send(R"({"id":2,"method":"press","params":{"keys":["l"]}})"); }
    };
    CHECK(game.pass().get_first_input() == 'l');
    REQUIRE(game.answers.size() == 1);
    CHECK(game.answers[0].find(R"("id":1)") != std::string::npos);
    CHECK(game.answers[0].find(R"("said":["walked"])") != std::string::npos);

    // The game waits a short while and times out: the second press is answered.
    game.at_read = [](int) {};
    inp_mngr.set_timeout(50);
    CHECK(game.pass().type == input_event_t::timeout);
    REQUIRE(game.answers.size() == 2);
    CHECK(game.answers[1].find(R"("id":2)") != std::string::npos);
    inp_mngr.set_timeout(-1);
}

TEST_CASE("access_bridge_does_not_answer_a_poll_that_does_not_wait", "[access_bridge]") {
    fake_game game;
    inp_mngr.set_timeout(0);
    game.send(R"({"id":3,"method":"press","params":{"keys":["s"]}})");

    CHECK(game.pass().get_first_input() == 's');
    // An activity polls ten times a second; it is not waiting for a key.
    game.pass();
    CHECK(game.answers.empty());

    inp_mngr.set_timeout(50);
    CHECK(game.pass().type == input_event_t::timeout);
    REQUIRE(game.answers.size() == 1);
    CHECK(game.answers[0].find(R"("id":3)") != std::string::npos);
    inp_mngr.set_timeout(-1);
}

TEST_CASE(
    "access_bridge_answers_a_look_at_once_and_refuses_what_is_out_of_date", "[access_bridge]") {
    fake_game game;
    inp_mngr.set_timeout(0);
    game.send(R"({"id":4,"method":"observe"})");
    game.send(R"({"id":5,"method":"press","params":{"keys":["x"],"taken":-1}})");
    game.send(R"({"id":6,"method":"jump"})");
    game.send(R"(not json)");
    game.pass();

    REQUIRE(game.answers.size() == 4);
    CHECK(game.answers[0].find(R"("id":4,"result")") != std::string::npos);
    CHECK(game.answers[1].find("observe again") != std::string::npos);
    CHECK(game.answers[2].find("no method jump") != std::string::npos);
    CHECK(game.answers[3].find(R"("error")") != std::string::npos);
    inp_mngr.set_timeout(-1);
}

TEST_CASE("access_bridge_runs_lua_and_gives_the_value", "[access_bridge][lua]") {
    fake_game game;
    inp_mngr.set_timeout(0);
    game.send(R"({"id":7,"method":"lua","params":{"code":"return 6 * 7"}})");
    game.send(R"json({"id":8,"method":"lua","params":{"code":"error('broken')"}})json");
    game.pass();

    REQUIRE(game.answers.size() == 2);
    CHECK(game.answers[0].find(R"("value":"42")") != std::string::npos);
    CHECK(game.answers[1].find("broken") != std::string::npos);
    inp_mngr.set_timeout(-1);
}
