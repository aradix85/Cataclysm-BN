-- A question that stops the game until it is answered.
local text = require("./text")

local prompt = {}

prompt.state = function(params)
  local ids = {}
  for i, option in ipairs(params.options) do
    ids[i] = option.id
  end
  local chosen = params.options[params.cursor]
  return {
    id = table.concat(ids, " "),
    -- While something is loading, the game turns a line in front of the text.
    title = text.clean(text.clean(params.text):gsub("^[|/\\-] ", "")),
    count = #ids > 0 and #ids or nil,
    cursor = params.cursor,
    row = chosen and { name = text.clean(chosen.name) },
  }
end

return prompt
