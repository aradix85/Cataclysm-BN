local place = require("../../../data/access/lib/place")

local function spot(dx, dy, dz, tiles) return { dx = dx, dy = dy, dz = dz, tiles = tiles } end

for word, step in pairs({
  north = { 0, -1 }, northeast = { 1, -1 }, east = { 1, 0 }, southeast = { 1, 1 },
  south = { 0, 1 }, southwest = { -1, 1 }, west = { -1, 0 }, northwest = { -1, -1 },
}) do
  check.equal(place.of(spot(step[1] * 3, step[2] * 3)), "3 " .. word, "In a list a place is one of eight directions, and a diagonal step is one step")
end
check.equal(place.of(spot(10, 1)), "10 east", "In a list the nearest of the eight directions is enough")
check.equal(place.at_cursor(spot(10, 1)), "1 south, 10 east", "At a cursor both axes are said, because it is moved step by step")
check.equal(place.at_cursor(spot(0, -4)), "4 north", "An axis without distance is not said")
check.equal(place.of(spot(0, 0)), "here", "Her own square has one word in a list")
check.equal(place.at_cursor(spot(0, 0, 0)), "here", "and the same word at a cursor")
check.equal(place.of(spot(3, 3, -1)), "3 southeast, 1 level down", "The level comes after the direction")
check.equal(place.at_cursor(spot(0, 0, 2)), "2 levels up", "Straight above is a level and no direction")
check.equal(place.of(spot(0, 5, 0, true)), "5 tiles south", "A distance on the map has its unit")
check.equal(place.heading("FOOD 3NE"), "Food 3 northeast", "The game's short direction is spelled out")
check.equal(place.heading("WEAPONS"), "Weapons", "A heading without one is only put in ordinary letters")
