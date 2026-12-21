local here = require("../../../data/access/lib/here")
local list = require("../../../data/access/lib/list")

local function zone(more)
  local z = { name = "subway station", tiles_wide = 3, tiles_high = 2 }
  for _, side in ipairs({ "north", "east", "south", "west" }) do
    z["reach_" .. side], z["seen_" .. side] = 20, 20
  end
  for key, value in pairs(more or {}) do
    z[key] = value
  end
  return z
end
local function facts(more)
  local wall = { steps = 0, blocked = true }
  local f = { zone = zone(), dark = false, reach = { north = wall, east = wall, south = wall, west = wall }, exits = {} }
  for key, value in pairs(more or {}) do
    f[key] = value
  end
  return f
end
local function said(rows)
  local out = {}
  for i, row in ipairs(rows) do
    out[i] = list.row(row)
  end
  return table.concat(out, " ")
end

check.equal(here.title(zone()), "Subway station, 3 by 2 tiles", "The place is named with its size")
check.equal(here.title(zone({ tiles_wide = 1, tiles_high = 1 })), "Subway station, 1 tile", "A single tile is not a sum")
check.equal(said(here.rows(facts())), "No room to walk. Seen all of it.", "Shut in, and nothing left to find")
check.equal(
  said(here.rows(facts({ reach = { north = { steps = 4, blocked = true }, east = { steps = 12 }, south = { steps = 0, blocked = true }, west = { steps = 1, blocked = true } } }))),
  "Room to walk: 4 north, 12 or more east, 1 west. Seen all of it.",
  "The room is said as steps she can take; a side without any is left out"
)
check.equal(said(here.rows(facts({ dark = true }))), "It is dark. No room to walk. Seen all of it.", "Darkness comes first, because it explains the rest")
check.equal(said(here.rows(facts({ zone = zone({ seen_south = 2, seen_west = 14, seen_east = 15 }) }))), "No room to walk. Unexplored to the south, west.", "A side counts as unexplored from six steps on")
check.equal(
  said(here.rows(facts({ exits = { { name = "wooden door", kind = "door", dx = 0, dy = 0 }, { name = "stairs", kind = "up", dx = 3, dy = 0 } } }))),
  "No room to walk. Seen all of it. wooden door, here. stairs up, 3 east.",
  "The ways out follow, and stairs say which way they go"
)
check.equal(
  said(here.places({ { name = "house", count = 12, dx = 2, dy = -2 }, { name = "mall", count = 1, dx = 0, dy = 5 } })),
  "house, 12 seen, 2 tiles northeast. mall, 5 tiles south.",
  "A kind of place says how many are known and where the nearest is"
)
