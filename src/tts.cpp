#include "tts.h"

#include <memory>
#include <string>
#include <utility>

#include "access_bridge.h"
#include "cached_options.h"

#if defined(_WIN32)
#include "catacharset.h"
#include "platform_win.h"
#endif

namespace
{

class null_sink : public tts::sink
{
    public:
        void output( const std::string & ) override {}
};

#if defined(_WIN32)

/** NVDA, through its controller client. Loaded at runtime: without the library the game is silent. */
class nvda_sink : public tts::sink
{
        // The interface of nvdaController.h: zero means success.
        using fn_text = unsigned long( __stdcall * )( const wchar_t * );

    public:
        explicit nvda_sink( HMODULE lib ) :
            speak_text( resolve( lib, "nvdaController_speakText" ) ),
            braille_message( resolve( lib, "nvdaController_brailleMessage" ) ) {}

        void output( const std::string &text ) override {
            const std::wstring wide = utf8_to_wstr( text );
            speak_text( wide.c_str() );
            braille_message( wide.c_str() );
        }

    private:
        static fn_text resolve( HMODULE lib, const char *name ) {
            return reinterpret_cast<fn_text>( GetProcAddress( lib, name ) );
        }

        fn_text speak_text;
        fn_text braille_message;
};

#endif // _WIN32

std::unique_ptr<tts::sink> make_screen_reader_sink()
{
#if defined(_WIN32)
    if( HMODULE lib = LoadLibraryW( L"nvdaControllerClient.dll" ) ) {
        return std::make_unique<nvda_sink>( lib );
    }
#endif
    return std::make_unique<null_sink>();
}

std::unique_ptr<tts::sink> make_default_sink()
{
    if( test_mode ) {
        return std::make_unique<tts::recording_sink>();
    }
    if( access_bridge::on() ) {
        return access_bridge::make_sink( access_bridge::silent() ? std::make_unique<null_sink>() :
                                         make_screen_reader_sink() );
    }
    return make_screen_reader_sink();
}

std::unique_ptr<tts::sink> &current_sink()
{
    static std::unique_ptr<tts::sink> s = make_default_sink();
    return s;
}

} // namespace

namespace tts
{

void output( const std::string &text )
{
    current_sink()->output( text );
}

std::unique_ptr<sink> set( std::unique_ptr<sink> s )
{
    return std::exchange( current_sink(), s ? std::move( s ) : make_default_sink() );
}

} // namespace tts
