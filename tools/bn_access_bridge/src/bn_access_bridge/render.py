"""The game's answer as text for the model: what was said, the screen, and what is marked."""

from __future__ import annotations

from typing import Any

# The sixteen colours by number, with the names the game gives them (`src/color.cpp`).
COLOURS = (
    "black",
    "red",
    "green",
    "brown",
    "blue",
    "magenta",
    "cyan",
    "light gray",
    "dark gray",
    "light red",
    "light green",
    "yellow",
    "light blue",
    "pink",
    "light cyan",
    "white",
)


def now(result: dict[str, Any], colours: bool = False) -> str:
    """What `observe` and `press` give: the keys taken, the speech, the screen, the marks.

    Marked are the stretches on a background; with `colours`, also the stretches whose
    letters have a colour of their own, such as a row greyed out as unavailable.
    """
    rows: list[str] = result["rows"]
    while rows and not rows[-1]:
        rows = rows[:-1]
    lines = [f"taken: {result['taken']}", "said:"]
    lines += [f"  {text}" for text in result["said"]] or ["  (nothing)"]
    lines.append(f"screen, {result['width']} by {result['height']}:")
    lines += rows
    marked = [style for style in result["styles"] if colours or style[4] != 0]
    if marked:
        lines.append("in colour:" if colours else "marked with a background:")
    for row, column, length, foreground, background in marked:
        text = rows[row][column : column + length].strip() if row < len(rows) else ""
        lines.append(
            f"  row {row + 1}, from column {column + 1}: {text!r}, "
            f"{COLOURS[foreground]} on {COLOURS[background]}"
        )
    return "\n".join(lines)
