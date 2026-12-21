local nearby = require("../../../data/access/lib/nearby")
local config = require("../../../data/access/config")

local things, creatures = config.screens.on_nearby_items, config.screens.on_nearby_monsters
local function at(cursor, name, category, dx, dy, dz)
  return { count = 2, cursor = cursor, entry = { text = name, category = category, dx = dx, dy = dy, dz = dz or 0 } }
end

check.reads(nearby, { at(1, "rock", "", 9, 9) }, "Things nearby, 2 entries. rock, 9 southeast, 1 of 2.", "A thing says where it lies, which the game only draws", things)
check.reads(nearby, { at(1, "rock", "", 9, 9), at(2, "axe", "TOOLS", 2, 0, -1) }, "Tools. axe, 2 east, 1 level down, 2 of 2.", "In groups the heading is said when it changes", things)
check.reads(nearby, { at(1, "zombie", "Hostile!", 0, -5) }, "Creatures nearby, 2 entries. zombie, hostile!, 5 north, 1 of 2.", "A creature says how it stands towards her before where it is", creatures)
check.reads(nearby, { { count = 0 } }, "Things nearby, no entries.", "Nothing in view says so", things)
