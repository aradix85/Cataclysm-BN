local opening = require("../../../data/access/lib/opening")

local function at(cursor, name, key, entry) return { heading = { text = name, key = key, cursor = cursor, count = 8 }, entry = entry } end
local function world(cursor, name, saves) return { text = name, key = "", saves = saves, cursor = cursor, count = 3 } end
local boston = at(3, "Load", "A", world(1, "Boston", 2))

check.reads(opening, { boston }, "Main menu, 8 entries. Load, submenu, a, 3 of 8. Boston, 2 characters, 1 of 3.", "The screen, the heading with its key, and what is chosen under it")
check.reads(opening, { boston, at(3, "Load", "A", world(2, "Ashfield", 0)) }, "Ashfield, no characters, 2 of 3.", "Stepping through a list says its row alone")
check.reads(opening, { boston, at(4, "Settings", "e", { text = "Options", key = "O", cursor = 1, count = 3 }) }, "Settings, submenu, e, 4 of 8. Options, o, 1 of 3.", "Another heading brings its own list")
check.reads(opening, { boston, at(8, "Quit", "q") }, "Quit, q, 8 of 8.", "A heading without a list is not a submenu")
