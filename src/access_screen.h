#pragma once

#include <string>
#include <vector>

/**
 * The text screen as the game last drew it, letter by letter with colours: what a
 * sighted player sees on a screen drawn with text. Only the tiles build keeps it.
 */
namespace access_screen
{

/**
 * A stretch of one row in one colour other than light grey on black. `column` and
 * `length` count letters of the row's text, so that they index it as it is given.
 */
struct style {
    int row;
    int column;
    int length;
    int foreground;
    int background;
};

struct screen {
    int width = 0;
    int height = 0;
    /** Each row as text, without the spaces at its end. */
    std::vector<std::string> rows;
    std::vector<style> styles;
};

auto read() -> screen;

} // namespace access_screen
