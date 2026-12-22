#pragma once

#include <string>

/**
 * The bridge's connection: a listener on the loopback address. Each client gets a
 * thread of its own; each line it sends goes to `access_bridge::submit`, and each
 * answer is written back to that client as a line, whenever it comes.
 */
namespace access_bridge::socket
{

/**
 * Starts listening on 127.0.0.1 at `port`, the text of a number. When that fails
 * the reason goes to the debug log and nothing listens: the game keeps running.
 */
auto listen( const std::string &port ) -> void;

} // namespace access_bridge::socket
