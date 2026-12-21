-- The answers no screen of the game gives: the place she is in with what leads
-- out of it, and the kinds of place she has seen on the map.
local config = require("../config")
local words = require("../words")
local text = require("./text")
local place = require("./place")

local here = {}

local SIDES = { "north", "east", "south", "west" }
local POINT = { north = 3, east = 1, south = 7, west = 5 }

here.title = function(zone)
  local name = text.capital(text.clean(zone.name))
  if zone.tiles_wide * zone.tiles_high == 1 then return words.one_tile:format(name) end
  return words.size:format(name, zone.tiles_wide, zone.tiles_high)
end

local function room(reach)
  local sides = {}
  for _, side in ipairs(SIDES) do
    local arm = reach[side]
    local steps = arm.blocked and tostring(arm.steps) or words.or_more:format(arm.steps)
    if not arm.blocked or arm.steps > 0 then sides[#sides + 1] = steps .. " " .. words.points[POINT[side]] end
  end
  return #sides > 0 and words.room:format(table.concat(sides, ", ")) or words.closed_in
end

local function unexplored(zone)
  local sides = {}
  for _, side in ipairs(SIDES) do
    if zone["reach_" .. side] - zone["seen_" .. side] >= config.unexplored_margin then
      sides[#sides + 1] = words.points[POINT[side]]
    end
  end
  return #sides > 0 and words.unexplored_to:format(table.concat(sides, ", ")) or words.seen_all
end

here.rows = function(facts)
  local rows = {}
  if facts.dark then rows[#rows + 1] = { name = words.dark } end
  rows[#rows + 1] = { name = room(facts.reach) }
  rows[#rows + 1] = { name = unexplored(facts.zone) }
  for _, exit in ipairs(facts.exits) do
    local leads = exit.kind ~= "door" and words[exit.kind] or "%s"
    rows[#rows + 1] = { name = leads:format(exit.name), place = place.of(exit) }
  end
  return rows
end

here.places = function(known)
  local rows = {}
  for i, kind in ipairs(known) do
    rows[i] = {
      name = kind.name,
      state = kind.count > 1 and words.seen:format(kind.count) or nil,
      place = place.of({ dx = kind.dx, dy = kind.dy, tiles = true }),
    }
  end
  return rows
end

return here
