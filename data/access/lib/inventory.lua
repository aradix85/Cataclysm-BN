-- Every screen on which something is chosen from what is carried or lies near.
local words = require("../words")
local text = require("./text")
local place = require("./place")

local inventory = {}

inventory.state = function(params)
  local entry = params.entry
  local state = { title = text.clean(params.title), count = params.count, cursor = params.cursor }
  if not entry then return state end
  local denial = text.clean(entry.denial)
  state.group = text.join(place.heading(text.clean(entry.category)), words.where[entry.where])
  state.row = {
    name = text.clean(entry.text),
    state = text.join(
      entry.marked > 0 and words.marked:format(entry.marked) or nil,
      denial ~= "" and denial or (not entry.enabled and words.unavailable or nil)
    ),
  }
  return state
end

return inventory
