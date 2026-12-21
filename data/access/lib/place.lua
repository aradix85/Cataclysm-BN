-- The words for where something is, seen from the player. A spot has dx, dy and
-- dz; south is positive, as on the game's map.
local words = require("../words")
local text = require("./text")

local place = {}

local function levels(dz)
  if dz == 1 then return words.one_level_up end
  if dz == -1 then return words.one_level_down end
  if dz > 0 then return words.levels_up:format(dz) end
  if dz < 0 then return words.levels_down:format(-dz) end
  return nil
end

local function point(dx, dy)
  local eighth = math.pi / 4
  return words.points[math.floor((math.atan(-dy, dx) + eighth / 2) / eighth) % 8 + 1]
end

local function said(flat, dz)
  local where = text.join(flat, levels(dz or 0))
  return where ~= "" and where or words.here
end

--- In a list: one direction. A step diagonally counts as one, as in the game.
place.of = function(spot)
  local dx, dy = spot.dx, spot.dy
  local steps = math.max(math.abs(dx), math.abs(dy))
  local form = spot.tiles and words.tiles or "%d %s"
  return said(steps > 0 and form:format(steps, point(dx, dy)) or nil, spot.dz)
end

--- At a cursor, which is moved step by step: both axes.
place.at_cursor = function(spot)
  local dx, dy = spot.dx, spot.dy
  local along = dy ~= 0 and ("%d %s"):format(math.abs(dy), point(0, dy)) or nil
  local across = dx ~= 0 and ("%d %s"):format(math.abs(dx), point(dx, 0)) or nil
  return said(text.join(along, across), spot.dz)
end

local SHORT = { E = 1, NE = 2, N = 3, NW = 4, W = 5, SW = 6, S = 7, SE = 8 }

--- A heading of the game's in ordinary letters: "FOOD 3NE" is food, 3 northeast.
place.heading = function(s)
  local head, steps, short = s:match("^(.-)%s*(%d+)(%u+)$")
  if not SHORT[short] then return text.calm(s) end
  return ("%s %d %s"):format(text.calm(head), steps, words.points[SHORT[short]])
end

return place
