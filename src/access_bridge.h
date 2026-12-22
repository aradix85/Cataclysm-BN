#pragma once

#include <functional>
#include <memory>
#include <string>

struct input_event;

namespace tts
{
class sink;
} // namespace tts

/**
 * The workbench through which a session plays and tests the running game.
 *
 * Off unless the environment variable `BN_ACCESS_BRIDGE` names a port. Then the
 * game listens on that port of the loopback address for one client at a time,
 * which sends one JSON request per line and gets one JSON answer per line, and
 * everything the layer says goes to the bridge instead of the screen reader.
 *
 * Requests arrive on a thread of their own and are carried out on the game's
 * thread, at the seam every key passes through. A key is handed to the game as
 * if typed; the answer to it comes when the game waits for the next key.
 *
 * The way of working follows the dev bridge of Cataclysm: Cleanwater Bomb
 * (https://github.com/CrimsonCrossBunker/Cataclysm-Cleanwater-Bomb, CC BY-SA 3.0),
 * and the names and shapes of the requests scarf005's MCP tools for Bright Nights
 * (https://github.com/cataclysmbn/Cataclysm-BN/pull/10801).
 */
namespace access_bridge
{

/** Whether the bridge is on. The first call starts it. */
auto on() -> bool;

/**
 * Whether the screen reader stays silent, for a trial: `BN_ACCESS_BRIDGE_SILENT` is set.
 * Otherwise the player hears everything and a session reads along.
 */
auto silent() -> bool;

/** The way out for speech while the bridge is on: kept for the bridge, then passed to `also`. */
auto make_sink( std::unique_ptr<tts::sink> also ) -> std::unique_ptr<tts::sink>;

/**
 * The seam: the game reads every key through here. `read` is the platform's own
 * read, which also draws the screen. Without the bridge it is called as it is.
 */
auto input( const std::function < auto()->input_event > &read ) -> input_event;

/** The seam while the bridge is on: what `input` does then. Exposed for tests. */
auto pass( const std::function < auto()->input_event > &read ) -> input_event;

/**
 * Queues one request, a line of JSON, from any thread. `answer` gets the answer,
 * a line of JSON, on the game's thread: at the next pass through the seam, and
 * for a press when the game waits for a key again.
 */
auto submit( const std::string &request,
             std::function<void( const std::string & )> answer ) -> void;

} // namespace access_bridge
