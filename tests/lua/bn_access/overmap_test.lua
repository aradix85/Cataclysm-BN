local overmap = require("../../../data/access/lib/overmap")

local function at(dx, dy, more)
  local params = { place = "forest", note = "", seen = true, explored = false, dx = dx, dy = dy, dz = 0, route = 0, action = "" }
  for key, value in pairs(more or {}) do
    params[key] = value
  end
  return params
end
local travel = { action = "CHOOSE_DESTINATION" }

check.reads(overmap, { at(0, 0) }, "Map. forest, here.", "The map opens on her own tile")
check.reads(overmap, { at(0, 0), at(2, -3, { place = "house in Boston", explored = true }) }, "house in Boston, explored, 3 north, 2 east.", "A tile says its name, whether she has been there, and both axes")
check.reads(overmap, { at(0, 0), at(1, 0, { seen = false }) }, "unexplored, 1 east.", "A tile she has not seen is not named")
check.reads(overmap, { at(0, 0), at(1, 0, { note = "shelter" }) }, "forest, 1 east. Note: shelter.", "Her own note belongs to the tile")
check.reads(overmap, { at(4, 0), at(4, 0, { route = 6, action = "CHOOSE_DESTINATION" }) }, "Route: 6 tiles.", "The travel key says how long the route is")
check.reads(overmap, { at(4, 0), at(4, 0, travel), at(4, 0, travel) }, "No route.", "No route is said each time it is asked")
check.reads(overmap, { at(4, 0, { seen = false }), at(4, 0, { seen = false, action = travel.action }) }, "Not on the map yet.", "and a tile not yet seen gives that as the reason")
check.reads(overmap, { at(0, 0), at(0, 0, travel) }, "You are here.", "as does her own tile")
