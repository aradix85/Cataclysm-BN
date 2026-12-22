#include "access_bridge_socket.h"

#include <memory>
#include <mutex>
#include <string>
#include <thread>

#include "access_bridge.h"
#include "debug.h"

#if defined(_WIN32)
#include "platform_win.h"
#include <winsock2.h>
#pragma comment(lib, "ws2_32.lib")
using socket_t = SOCKET;
static constexpr socket_t no_socket = INVALID_SOCKET;
static auto close_socket( socket_t s ) -> void
{
    closesocket( s );
}
#else
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>
using socket_t = int;
static constexpr socket_t no_socket = -1;
static auto close_socket( socket_t s ) -> void
{
    close( s );
}
#endif

namespace access_bridge::socket
{

namespace
{

/** One client. Answers can come after it has left; they are then dropped. */
class client
{
    public:
        explicit client( socket_t s ) : s_( s ) {}

        auto write( const std::string &line ) -> void {
            const std::string out = line + "\n";
            std::lock_guard<std::mutex> lock( mutex_ );
            for( size_t sent = 0; open_ && sent < out.size(); ) {
                const int n = send( s_, out.data() + sent, static_cast<int>( out.size() - sent ), 0 );
                if( n <= 0 ) {
                    open_ = false;
                }
                sent += n > 0 ? n : 0;
            }
        }

        auto close() -> void {
            std::lock_guard<std::mutex> lock( mutex_ );
            open_ = false;
            close_socket( s_ );
        }

    private:
        socket_t s_;
        std::mutex mutex_;
        bool open_ = true;
};

auto serve( socket_t s ) -> void
{
    const auto c = std::make_shared<client>( s );
    std::string pending;
    char buffer[4096];
    for( int n; ( n = recv( s, buffer, sizeof( buffer ), 0 ) ) > 0; ) {
        pending.append( buffer, n );
        for( size_t end; ( end = pending.find( '\n' ) ) != std::string::npos; ) {
            const std::string line = pending.substr( 0, end );
            pending.erase( 0, end + 1 );
            submit( line, [c]( const std::string & answer ) {
                c->write( answer );
            } );
        }
    }
    c->close();
}

} // namespace

auto listen( const int port ) -> void
{
#if defined(_WIN32)
    WSADATA wsa;
    if( WSAStartup( MAKEWORD( 2, 2 ), &wsa ) != 0 ) {
        DebugLog( DL::Error, DC::Main ) << "bridge: no sockets on this system";
        return;
    }
#endif
    const socket_t listener = ::socket( AF_INET, SOCK_STREAM, IPPROTO_TCP );
    sockaddr_in address{};
    address.sin_family = AF_INET;
    address.sin_addr.s_addr = htonl( INADDR_LOOPBACK );
    address.sin_port = htons( static_cast<unsigned short>( port ) );
    if( listener == no_socket ||
        bind( listener, reinterpret_cast<sockaddr *>( &address ), sizeof( address ) ) != 0 ||
        ::listen( listener, 1 ) != 0 ) {
        DebugLog( DL::Error, DC::Main ) << "bridge: cannot listen on port " << port;
        return;
    }
    DebugLog( DL::Info, DC::Main ) << "bridge: listening on port " << port;
    std::thread( [listener]() {
        for( socket_t s; ( s = accept( listener, nullptr, nullptr ) ) != no_socket; ) {
            serve( s );
        }
    } ).detach();
}

} // namespace access_bridge::socket
