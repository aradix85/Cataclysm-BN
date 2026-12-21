local words = require("../words")
local text = require("./text")
local place = require("./place")

local overmap = {}

-- The key that shows a route draws only a line, and nothing where there is none.
local function no_route(params)
  if params.action ~= "CHOOSE_DESTINATION" or params.route > 0 then return nil end
  if params.dx == 0 and params.dy == 0 and params.dz == 0 then return words.already_here end
  return params.seen and words.no_route or words.not_on_map
end

overmap.state = function(params, before)
  local notes = {}
  local note = text.clean(params.note)
  if note ~= "" then notes[#notes + 1] = words.note:format(note) end
  if params.route > 0 then
    notes[#notes + 1] = params.route == 1 and words.one_tile_route or words.route:format(params.route)
  end
  return {
    title = words.map,
    row = {
      name = params.seen and text.clean(params.place) or words.unexplored,
      state = params.explored and words.explored or nil,
      place = place.at_cursor(params),
    },
    notes = notes,
    answer = before and no_route(params) or nil,
  }
end

return overmap
