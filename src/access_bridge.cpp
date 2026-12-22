#include "access_bridge.h"

#include <algorithm>
#include <cstdlib>
#include <deque>
#include <functional>
#include <memory>
#include <mutex>
#include <optional>
#include <sstream>
#include <stdexcept>
#include <string>
#include <utility>
#include <vector>

#include "access_bridge_socket.h"
#include "access_layer.h"
#include "access_screen.h"
#include "catalua/catalua_impl.h"
#include "catalua_sol.h"
#include "init.h"
#include "input.h"
#include "json.h"
#include "tts.h"

namespace access_bridge
{

namespace
{

using answer_fn = std::function<void( const std::string & )>;

struct request {
    std::string line;
    answer_fn answer;
};

/** Shared between the socket's thread and the game's thread. */
struct shared_state {
    std::mutex mutex;
    std::deque<request> requests;
    std::vector<std::string> said;
};

/** Only the game's thread touches these. */
struct game_state {
    std::deque<input_event> keys;
    /** The press that answers when the game next waits for a key. */
    answer_fn pending;
    int pending_id = 0;
    /** How many keys the game has taken, real or from the bridge. */
    int taken = 0;
};

auto shared() -> shared_state &
{
    static shared_state s;
    return s;
}

auto game() -> game_state &
{
    static game_state g;
    return g;
}

/** Keeps what is said for the bridge, and passes it on to the screen reader too. */
class bridge_sink : public tts::sink
{
    public:
        explicit bridge_sink( std::unique_ptr<tts::sink> also ) : also_( std::move( also ) ) {}

        void output( const std::string &text ) override {
            {
                std::lock_guard<std::mutex> lock( shared().mutex );
                shared().said.push_back( text );
            }
            also_->output( text );
        }

    private:
        std::unique_ptr<tts::sink> also_;
};

auto take_said() -> std::vector<std::string>
{
    std::lock_guard<std::mutex> lock( shared().mutex );
    return std::exchange( shared().said, {} );
}

auto take_requests() -> std::deque<request>
{
    std::lock_guard<std::mutex> lock( shared().mutex );
    return std::exchange( shared().requests, {} );
}

/** One line of JSON: `{"id":…,` then what `body` writes, then `}`. */
auto answer_line( const int id, const std::function<void( JsonOut & )> &body ) -> std::string
{
    std::ostringstream stream;
    JsonOut json( stream );
    json.start_object();
    json.member( "id", id );
    body( json );
    json.end_object();
    return stream.str();
}

auto error_line( const int id, const std::string &message ) -> std::string
{
    return answer_line( id, [&]( JsonOut & json ) {
        json.member( "error", message );
    } );
}

auto write_screen( JsonOut &json ) -> void
{
    const access_screen::screen s = access_screen::read();
    json.member( "width", s.width );
    json.member( "height", s.height );
    json.member( "rows", s.rows );
    json.member( "styles" );
    json.start_array();
    for( const access_screen::style &st : s.styles ) {
        json.write( std::vector<int> { st.row, st.column, st.length, st.foreground, st.background } );
    }
    json.end_array();
}

/** What the game says and shows now, and how many keys it has taken. */
auto now_line( const int id ) -> std::string
{
    return answer_line( id, [&]( JsonOut & json ) {
        json.member( "result" );
        json.start_object();
        json.member( "taken", game().taken );
        json.member( "said", take_said() );
        write_screen( json );
        json.end_object();
    } );
}

/** A key by the name the keybindings use, such as `j`, `RETURN` or `F7`. */
auto key_event( const std::string &name ) -> input_event
{
    const int code = inp_mngr.get_keycode( name );
    if( code == 0 ) {
        throw std::runtime_error( "no key named " + name );
    }
    input_event event( code, input_event_t::keyboard );
    if( code >= ' ' && code < 0x7f ) {
        // A letter also arrives as text, as the game gets it from a keyboard.
        event.text = std::string( 1, static_cast<char>( code ) );
    }
    return event;
}

auto press( const int id, const JsonObject &params, const answer_fn &answer ) -> void
{
    std::deque<input_event> keys;
    for( JsonArray names = params.get_array( "keys" ); names.has_more(); ) {
        keys.push_back( key_event( names.next_string() ) );
    }
    if( game().pending ) {
        // The game is busy, as during an activity, and a key is sent to break in.
        std::exchange( game().pending, {} )( error_line( game().pending_id,
                                             "the game did not wait for a key before the next press" ) );
    }
    game().keys = std::move( keys );
    game().pending = answer;
    game().pending_id = id;
}

auto lua( const int id, const JsonObject &params ) -> std::string
{
    cata::lua_state *state = DynamicDataLoader::get_instance().lua.get();
    if( state == nullptr ) {
        state = cata::access::boot_state();
    }
    if( state == nullptr ) {
        return error_line( id, "no Lua yet" );
    }
    sol::state &l = state->lua;
    const sol::load_result loaded = l.load( params.get_string( "code" ), "bridge" );
    if( !loaded.valid() ) {
        const sol::error err = loaded;
        return error_line( id, err.what() );
    }
    const sol::protected_function run = loaded;
    const sol::protected_function_result result = run();
    if( !result.valid() ) {
        const sol::error err = result;
        return error_line( id, err.what() );
    }
    const sol::object value = result;
    const std::string text = l["tostring"]( value );
    return answer_line( id, [&]( JsonOut & json ) {
        json.member( "result" );
        json.start_object();
        json.member( "value", text );
        json.end_object();
    } );
}

auto carry_out( const request &r ) -> void
{
    int id = 0;
    try {
        std::istringstream stream( r.line );
        JsonIn in( stream );
        const JsonObject json = in.get_object();
        json.allow_omitted_members();
        id = json.get_int( "id" );
        const std::string method = json.get_string( "method" );
        const JsonObject params = json.has_member( "params" ) ? json.get_object( "params" ) :
                                  JsonObject();
        params.allow_omitted_members();
        // A press or a Lua chunk acts on what the client last saw; refuse it when that is gone.
        if( method != "observe" && params.has_member( "taken" ) &&
            params.get_int( "taken" ) != game().taken ) {
            r.answer( error_line( id, "the game took a key since; observe again" ) );
            return;
        }
        if( method == "observe" ) {
            r.answer( now_line( id ) );
        } else if( method == "press" ) {
            press( id, params, r.answer );
        } else if( method == "lua" ) {
            r.answer( lua( id, params ) );
        } else {
            r.answer( error_line( id, "no method " + method ) );
        }
    } catch( const std::exception &err ) {
        r.answer( error_line( id, err.what() ) );
    }
}

auto carry_out_requests() -> void
{
    for( const request &r : take_requests() ) {
        carry_out( r );
    }
}

/** Reads without waiting, so that the screen is drawn and the window kept alive. */
auto draw( const std::function < auto()->input_event > &read ) -> input_event
{
    const int timeout = inp_mngr.get_timeout();
    inp_mngr.set_timeout( 0 );
    const input_event event = read();
    inp_mngr.set_timeout( timeout );
    return event;
}

/** A key, a click or text: what the player gave, as against nothing in time. */
auto is_input( const input_event &event ) -> bool
{
    return event.type != input_event_t::timeout && event.type != input_event_t::error;
}

auto next_key() -> std::optional<input_event>
{
    if( game().keys.empty() ) {
        return std::nullopt;
    }
    input_event key = game().keys.front();
    game().keys.pop_front();
    return key;
}

auto answer_pending() -> void
{
    if( !game().pending ) {
        return;
    }
    const answer_fn answer = std::exchange( game().pending, {} );
    answer( now_line( game().pending_id ) );
}

/** How long one wait for a real key lasts before the requests are looked at again. */
constexpr int slice_ms = 20;

auto take( input_event event ) -> input_event
{
    if( is_input( event ) ) {
        ++game().taken;
    }
    return event;
}

} // namespace

auto on() -> bool
{
    static const bool started = []() {
        const char *port = std::getenv( "BN_ACCESS_BRIDGE" );
        if( port == nullptr ) {
            return false;
        }
        socket::listen( port );
        return true;
    }
    ();
    return started;
}

auto silent() -> bool
{
    return std::getenv( "BN_ACCESS_BRIDGE_SILENT" ) != nullptr;
}

auto make_sink( std::unique_ptr<tts::sink> also ) -> std::unique_ptr<tts::sink>
{
    return std::make_unique<bridge_sink>( std::move( also ) );
}

auto submit( const std::string &line, answer_fn answer ) -> void
{
    std::lock_guard<std::mutex> lock( shared().mutex );
    shared().requests.push_back( { line, std::move( answer ) } );
}

auto input( const std::function < auto()->input_event > &read ) -> input_event
{
    return on() ? pass( read ) : read();
}

auto pass( const std::function < auto()->input_event > &read ) -> input_event
{
    carry_out_requests();
    const int timeout = inp_mngr.get_timeout();
    // Draws the screen. A key the player typed meanwhile goes first, so that none is lost.
    const input_event drawn = draw( read );
    if( is_input( drawn ) ) {
        return take( drawn );
    }
    if( std::optional<input_event> key = next_key() ) {
        return take( *key );
    }
    if( timeout == 0 ) {
        // A poll, as during an activity: the game does not wait for a key here.
        return drawn;
    }
    answer_pending();
    for( int waited = 0; ; waited += slice_ms ) {
        carry_out_requests();
        if( std::optional<input_event> key = next_key() ) {
            return take( *key );
        }
        inp_mngr.set_timeout( timeout < 0 ? slice_ms : std::min( slice_ms, timeout - waited ) );
        const input_event event = read();
        inp_mngr.set_timeout( timeout );
        if( event.type != input_event_t::timeout || ( timeout > 0 && waited + slice_ms >= timeout ) ) {
            return take( event );
        }
    }
}

} // namespace access_bridge
