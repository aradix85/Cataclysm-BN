-- Every ordinary menu of the game.
local words = require("../words")
local text = require("./text")

local menu = {}

menu.state = function(params)
  local entry = params.entry
  local name = entry and text.clean(entry.text) or ""
  -- A trailing ellipsis is the game's only sign that Enter opens another menu.
  local plain = name:gsub("%s*%.%.%.$", ""):gsub("%s*\226\128\166$", "")
  local title, header = text.calm(text.clean(params.title)), text.calm(text.clean(params.text))
  return {
    id = params.category,
    title = title == header and title or text.join(title, header),
    count = params.count,
    cursor = params.cursor,
    row = entry and {
      name = plain,
      state = text.join(
        plain ~= name and words.submenu or nil,
        text.clean(entry.column),
        entry.enabled == false and words.unavailable or nil
      ),
    },
  }
end

return menu
