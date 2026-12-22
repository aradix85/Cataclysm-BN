"""The game's answer as text for the model: what was said, the screen, and what is marked."""

from __future__ import annotations

from typing import Any

# The curses colours by number, as `catacurses::base_color` numbers them.
COLOURS = ("black", "red", "green", "yellow", "blue", "magenta", "cyan", "white")


def colour(number: int) -> str:
    return COLOURS[number % 8] if number < 8 else f"light {COLOURS[number % 8]}"


def now(result: dict[str, Any]) -> str:
    """What `observe` and `press` give: the keys taken, the speech, the screen, the marks."""
    rows: list[str] = result["rows"]
    while rows and not rows[-1]:
        rows = rows[:-1]
    lines = [f"taken: {result['taken']}", "said:"]
    lines += [f"  {text}" for text in result["said"]] or ["  (nothing)"]
    lines.append(f"screen, {result['width']} by {result['height']}:")
    lines += rows
    marked = [style for style in result["styles"] if style[4] != 0]
    if marked:
        lines.append("marked with a background:")
    for row, column, length, foreground, background in marked:
        text = rows[row][column : column + length].strip() if row < len(rows) else ""
        lines.append(
            f"  row {row + 1}, from column {column + 1}: {text!r}, "
            f"{colour(foreground)} on {colour(background)}"
        )
    return "\n".join(lines)
