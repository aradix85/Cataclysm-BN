-- The screen with two panes: from one place to another.
local words = require("../words")
local text = require("./text")

local advanced_inventory = {}

-- The game writes "South West" where every other screen has one word.
local function area(s) return (text.clean(s):lower():gsub("^(%a+th) (%a+st)$", "%1%2")) end

local function pane(side)
  local vehicle = text.clean(side.vehicle)
  return vehicle ~= "" and words.at:format(vehicle, area(side.area)) or area(side.area)
end

advanced_inventory.state = function(params)
  local entry = params.entry
  return {
    title = words.from_to:format(pane(params.source), pane(params.destination)),
    count = params.count,
    cursor = params.cursor,
    group = entry and text.calm(text.clean(entry.category)) or nil,
    row = entry and { name = text.clean(entry.text), place = area(entry.square) },
  }
end

return advanced_inventory
