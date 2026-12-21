-- Everything the layer asks the game. The other modules decide without asking.
local config = require("../config")

local gather = {}

local function name_of(pos)
  local map = gapi.get_map()
  local furn = map:get_furn_at(pos)
  if not furn:str_id():is_null() then return furn:obj():name() end
  return map:get_ter_at(pos):obj():name()
end

--- A square under the look cursor. A creature she cannot see is not named; one
--- she senses in another way comes in the game's own words.
gather.square = function(params)
  local you, cursor = gapi.get_avatar(), params.cursor
  local at = you:get_pos_ms()
  local dx, dy, dz = cursor.x - at.x, cursor.y - at.y, cursor.z - at.z
  local own = dx == 0 and dy == 0 and dz == 0
  local critter = not own and gapi.get_creature_at(cursor, false) or nil

  local sensed = {}
  if critter and params.sight ~= "clear" then
    if perception.sees_with_infrared(you, critter) then
      sensed = perception.describe_infrared(critter)
    elseif perception.sees_with_specials(you, critter) then
      sensed = perception.describe_specials(critter)
    end
  end

  return {
    sight = params.sight,
    peeking = params.peeking,
    name = name_of(cursor),
    area = perception.area_name_at(cursor),
    creature = critter and perception.sees_creature(you, critter) and critter:get_name() or nil,
    sensed = sensed,
    sound = perception.sound_at(cursor),
    items = #gapi.get_map():get_items_at(cursor),
    dx = dx,
    dy = dy,
    dz = dz,
  }
end

--- What a step changes: the ground, the region, or neither.
gather.step = function(params)
  local ground, area = name_of(params.to), perception.area_name_at(params.to)
  return {
    ground = ground ~= name_of(params.from) and ground or nil,
    area = area ~= perception.area_name_at(params.from) and area or nil,
  }
end

-- How far she can walk one way, as far as she knows.
local function arm(at, dx, dy)
  for steps = 1, config.room_reach do
    local pos = coords.tripoint_bub_ms(at.x + dx * steps, at.y + dy * steps, at.z)
    if not perception.knows_square(pos) then return { steps = steps - 1 } end
    if perception.move_cost_at(pos) == 0 then return { steps = steps - 1, blocked = true } end
  end
  return { steps = config.room_reach }
end

gather.here = function()
  local at = gapi.get_avatar():get_pos_ms()
  return {
    zone = perception.zone_around_player(),
    exits = perception.exits_in_zone(),
    dark = perception.is_unlit_at(at),
    reach = { north = arm(at, 0, -1), east = arm(at, 1, 0), south = arm(at, 0, 1), west = arm(at, -1, 0) },
  }
end

return gather
