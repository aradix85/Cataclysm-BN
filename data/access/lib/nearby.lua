-- The things and the creatures in view.
local text = require("./text")
local place = require("./place")

local nearby = {}

nearby.state = function(params, _, entry)
  local row = params.entry
  local category = row and text.clean(row.category)
  return {
    title = entry.title,
    count = params.count,
    cursor = params.cursor,
    group = row and entry.category == "group" and text.calm(category) or nil,
    row = row and {
      name = text.clean(row.text),
      state = entry.category == "state" and category:lower() or nil,
      place = place.of(row),
    },
  }
end

return nearby
