#include "access_screen.h"

#include <string>
#include <vector>

#if defined(TILES)
#include "cursesdef.h"
#include "cursesport.h"

// The text screen of the tiles build, in src/sdltiles.cpp.
extern std::vector<cata_cursesport::curseline> terminal_framebuffer;
#endif

namespace access_screen
{

#if defined(TILES)
namespace
{

constexpr int plain_foreground = catacurses::white;
constexpr int plain_background = catacurses::black;

auto is_plain( const cata_cursesport::cursecell &cell ) -> bool
{
    return cell.BG == plain_background && ( cell.FG == plain_foreground || cell.ch == " " ||
                                            cell.ch.empty() );
}

/** Letters, not bytes: every byte that does not continue a letter starts one. */
auto letters( const std::string &text ) -> int
{
    int count = 0;
    for( const char byte : text ) {
        count += ( static_cast<unsigned char>( byte ) & 0xC0 ) != 0x80 ? 1 : 0;
    }
    return count;
}

auto read_row( const cata_cursesport::curseline &line, const int row, screen &out ) -> void
{
    std::string text;
    const int width = static_cast<int>( line.chars.size() );
    for( int column = 0; column < width; ) {
        const cata_cursesport::cursecell &first = line.chars[column];
        int end = column + 1;
        while( end < width && line.chars[end].FG == first.FG && line.chars[end].BG == first.BG ) {
            ++end;
        }
        const int start = letters( text );
        bool plain = true;
        for( int i = column; i < end; ++i ) {
            // An empty cell is the second half of a wide letter.
            text += line.chars[i].ch;
            plain = plain && is_plain( line.chars[i] );
        }
        if( !plain ) {
            out.styles.push_back( { row, start, letters( text ) - start, first.FG, first.BG } );
        }
        column = end;
    }
    text.erase( text.find_last_not_of( ' ' ) + 1 );
    out.rows.push_back( text );
}

} // namespace
#endif

auto read() -> screen
{
    screen out;
#if defined(TILES)
    out.height = static_cast<int>( terminal_framebuffer.size() );
    out.width = out.height > 0 ? static_cast<int>( terminal_framebuffer.front().chars.size() ) : 0;
    for( int row = 0; row < out.height; ++row ) {
        read_row( terminal_framebuffer[row], row, out );
    }
#endif
    return out;
}

} // namespace access_screen
