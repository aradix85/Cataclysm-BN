-- The morale screen has no selection, so the reading position is kept here.
local words = require("../words")
local text = require("./text")

local morale = {}

local function step(cursor, action, count)
  if action == "DOWN" then return cursor % count + 1 end
  if action == "UP" then return (cursor - 2) % count + 1 end
  return math.min(cursor, count)
end

morale.state = function(params, before)
  local rows = params.rows
  local cursor = #rows > 0 and step(before and before.cursor or 1, before and params.action, #rows) or nil
  local row = rows[cursor]
  local figures = {}
  for _, figure in ipairs(params.summary) do
    figures[#figures + 1] = text.clean(figure.text) .. " " .. text.clean(figure.value)
  end
  return {
    title = text.join(text.clean(params.title), words.total_morale:format(params.total)),
    count = #rows,
    cursor = cursor,
    row = row and { name = text.clean(row.text), state = text.clean(row.value) },
    help = table.concat(figures, ", "),
  }
end

return morale
