#pragma once

/**
 * The bridge's connection: a listener on the loopback address, on a thread of its
 * own. Each line a client sends goes to `access_bridge::submit`, and each answer
 * is written back to that client as a line, whenever it comes. One client at a
 * time; the next is accepted when it leaves.
 */
namespace access_bridge::socket
{

/**
 * Starts listening on 127.0.0.1:`port`. When that fails the reason goes to the
 * debug log and nothing listens: the game keeps running.
 */
auto listen( int port ) -> void;

} // namespace access_bridge::socket
