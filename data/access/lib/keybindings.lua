local words = require("../words")
local text = require("./text")

local keybindings = {}

keybindings.state = function(params)
  local entry, keys = params.entry, params.keys
  local state = nil
  if entry and params.picking then
    state = entry.letter
  elseif entry then
    state = words.scope[entry.scope] and text.join(entry.column, words.scope[entry.scope]) or words.no_key
  end
  return {
    id = params.category,
    title = text.clean(params.title),
    count = params.count,
    cursor = params.cursor,
    row = entry and { name = text.clean(entry.text), state = state },
    help = keys and words.change_key:format(keys.add_local, keys.add_global, keys.remove) or nil,
  }
end

return keybindings
