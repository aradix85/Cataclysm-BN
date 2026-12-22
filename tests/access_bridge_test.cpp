#include "access_bridge.h"
#include "access_screen.h"
#include "catch/catch.hpp"
#include "cursesdef.h"
#include "cursesport.h"
#include "input.h"
#include "tts.h"

#include <functional>
#include <memory>
#include <string>
#include <utility>
#include <vector>

// The seam with the bridge on, driven by a stand-in for the platform's read. The
// stand-in answers as the tiles build does when nothing is typed: an error
// for a read that does not wait, a timeout for one that does.

// The text screen of the tiles build, in src/sdltiles.cpp.
extern std::vector<cata_cursesport::curseline> terminal_framebuffer;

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
    /** What the player types, handed out by the next read. */
    std::vector<input_event> typed;

    auto read() -> input_event {
        at_read(++reads);
        if (!typed.empty()) {
            const input_event key = typed.front();
            typed.erase(typed.begin());
            return key;
        }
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

    /** Lets the game wait a short while, which answers a press still pending. */
    auto wait_briefly() -> void {
        at_read = [](int) {};
        inp_mngr.set_timeout(50);
        pass();
        inp_mngr.set_timeout(-1);
    }

    /** The count of keys taken, as an observe gives it. */
    auto taken() -> int {
        inp_mngr.set_timeout(0);
        send(R"({"id":99,"method":"observe"})");
        pass();
        const std::string& answer = answers.back();
        const size_t at = answer.find(R"("taken":)") + 8;
        return std::stoi(answer.substr(at));
    }
};

/** Puts the bridge's way out for speech in place for one test, and listens behind it. */
struct bridge_speech {
    tts::recording_sink* screen_reader = nullptr;
    std::unique_ptr<tts::sink> previous = tts::set(access_bridge::make_sink([this] {
        auto recorder = std::make_unique<tts::recording_sink>();
        screen_reader = recorder.get();
        return recorder;
    }()));
    ~bridge_speech() { tts::set(std::move(previous)); }
};

auto contains(const std::string& text, const std::string& part) -> bool {
    return text.find(part) != std::string::npos;
}

} // namespace

TEST_CASE("access_bridge_hands_keys_over_and_answers_when_the_game_waits", "[access_bridge]") {
    const bridge_speech speech;
    fake_game game;
    inp_mngr.set_timeout(-1);
    game.send(R"({"id":1,"method":"press","params":{"keys":["j","RETURN"]}})");

    const input_event j = game.pass();
    CHECK(j.get_first_input() == 'j');
    // A letter also arrives as text, as from a keyboard; a named key does not.
    CHECK(j.text == "j");
    tts::output("walked");
    CHECK(game.pass().text.empty());
    CHECK(game.answers.empty());

    // No key is left and the game waits: the press is answered with what was
    // said, and the client's next key ends the wait.
    game.at_read = [&](const int reads) {
        if (reads == 3) { game.send(R"({"id":2,"method":"press","params":{"keys":["l"]}})"); }
    };
    CHECK(game.pass().get_first_input() == 'l');
    REQUIRE(game.answers.size() == 1);
    CHECK(contains(game.answers[0], R"("id":1)"));
    CHECK(contains(game.answers[0], R"("said":["walked"])"));
    // The player hears it too: a session reads along unless the trial is silent.
    CHECK(speech.screen_reader->said() == std::vector<std::string>{"walked"});

    game.wait_briefly();
    REQUIRE(game.answers.size() == 2);
    CHECK(contains(game.answers[1], R"("id":2)"));
}

TEST_CASE("access_bridge_does_not_answer_a_poll_that_does_not_wait", "[access_bridge]") {
    fake_game game;
    inp_mngr.set_timeout(0);
    game.send(R"({"id":3,"method":"press","params":{"keys":["s"]}})");

    CHECK(game.pass().get_first_input() == 's');
    // An activity polls ten times a second; it is not waiting for a key.
    game.pass();
    CHECK(game.answers.empty());

    game.wait_briefly();
    REQUIRE(game.answers.size() == 1);
    CHECK(contains(game.answers[0], R"("id":3)"));
}

TEST_CASE("access_bridge_lets_a_new_press_break_into_a_busy_game", "[access_bridge]") {
    fake_game game;
    inp_mngr.set_timeout(0);
    game.send(R"({"id":4,"method":"press","params":{"keys":["s"]}})");
    game.pass();
    game.send(R"({"id":5,"method":"press","params":{"keys":["ESC"]}})");

    CHECK(game.pass().get_first_input() == KEY_ESCAPE);
    REQUIRE(game.answers.size() == 1);
    CHECK(contains(game.answers[0], R"("id":4,"error")"));

    game.wait_briefly();
    REQUIRE(game.answers.size() == 2);
    CHECK(contains(game.answers[1], R"("id":5,"result")"));
}

TEST_CASE("access_bridge_gives_a_typed_key_before_its_own", "[access_bridge]") {
    fake_game game;
    inp_mngr.set_timeout(-1);
    game.typed.push_back(input_event('x', input_event_t::keyboard));
    game.send(R"({"id":6,"method":"press","params":{"keys":["y"]}})");

    CHECK(game.pass().get_first_input() == 'x');
    CHECK(game.pass().get_first_input() == 'y');
    game.wait_briefly();
}

TEST_CASE("access_bridge_refuses_what_is_out_of_date_and_takes_what_is_not", "[access_bridge]") {
    fake_game game;
    const int taken = game.taken();
    game.send(R"({"id":7,"method":"press","params":{"keys":["x"],"taken":-1}})");
    game.send(
        R"({"id":8,"method":"press","params":{"keys":["x"],"taken":)" + std::to_string(taken)
        + "}}");

    CHECK(game.pass().get_first_input() == 'x');
    CHECK(contains(game.answers.back(), "observe again"));
    game.wait_briefly();
    CHECK(contains(game.answers.back(), R"("id":8,"result")"));
}

TEST_CASE("access_bridge_answers_what_it_cannot_do_with_an_error", "[access_bridge]") {
    fake_game game;
    inp_mngr.set_timeout(0);
    game.send(R"({"id":9,"method":"press","params":{"keys":["NOKEY"]}})");
    game.send(R"({"id":10,"method":"jump"})");
    game.send(R"(not json)");
    game.pass();

    REQUIRE(game.answers.size() == 3);
    CHECK(contains(game.answers[0], "no key named NOKEY"));
    CHECK(contains(game.answers[1], "no method jump"));
    CHECK(contains(game.answers[2], R"("error")"));
    inp_mngr.set_timeout(-1);
}

TEST_CASE("access_bridge_gives_each_word_once", "[access_bridge]") {
    const bridge_speech speech;
    fake_game game;
    tts::output("a zombie");
    inp_mngr.set_timeout(0);
    game.send(R"({"id":11,"method":"observe"})");
    game.send(R"({"id":12,"method":"observe"})");
    game.pass();

    REQUIRE(game.answers.size() == 2);
    CHECK(contains(game.answers[0], R"("said":["a zombie"])"));
    CHECK(contains(game.answers[1], R"("said":[])"));
    inp_mngr.set_timeout(-1);
}

TEST_CASE("access_bridge_runs_lua_and_gives_the_value", "[access_bridge][lua]") {
    fake_game game;
    inp_mngr.set_timeout(0);
    game.send(R"({"id":13,"method":"lua","params":{"code":"return 6 * 7"}})");
    game.send(R"json({"id":14,"method":"lua","params":{"code":"error('broken')"}})json");
    game.pass();

    REQUIRE(game.answers.size() == 2);
    CHECK(contains(game.answers[0], R"("value":"42")"));
    CHECK(contains(game.answers[1], "broken"));
    inp_mngr.set_timeout(-1);
}

TEST_CASE("access_screen_reads_letters_and_marks", "[access_bridge]") {
    using cata_cursesport::cursecell;
    using cata_cursesport::curseline;
    const auto cell = [](const std::string& ch, const int fg, const int bg) {
        cursecell c(ch);
        c.FG = static_cast<catacurses::base_color>(fg);
        c.BG = static_cast<catacurses::base_color>(bg);
        return c;
    };
    const int grey = catacurses::white;
    const int blue = catacurses::blue;
    curseline line;
    // A wide letter takes two cells, the second empty; then a marked word; then spaces.
    line.chars =
        {cell("日", grey, 0),   cell("", grey, 0),  cell(" ", grey, 0), cell("o", grey, blue),
         cell("k", grey, blue), cell(" ", grey, 0), cell(" ", grey, 0)};
    const std::vector<curseline> before = std::exchange(terminal_framebuffer, {line});

    const access_screen::screen screen = access_screen::read();
    terminal_framebuffer = before;

    CHECK(screen.width == 7);
    REQUIRE(screen.rows.size() == 1);
    CHECK(screen.rows[0] == "日 ok");
    REQUIRE(screen.styles.size() == 1);
    // Counted in letters of the text, so the mark points at "ok" after the wide letter.
    CHECK(screen.styles[0].column == 2);
    CHECK(screen.styles[0].length == 2);
    CHECK(screen.styles[0].background == blue);
}
