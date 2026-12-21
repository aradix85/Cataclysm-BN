-- The screen the game opens on: headings along the top, and a list under some.
local words = require("../words")
local text = require("./text")
local list = require("./list")

local opening = {}

local function characters(saves)
  if saves == 0 then return words.no_characters end
  if saves == 1 then return words.one_character end
  return words.characters:format(saves)
end

opening.state = function(params)
  local heading, entry = params.heading, params.entry
  return {
    title = words.main_menu,
    count = heading.count,
    cursor = heading.cursor,
    row = { name = text.clean(heading.text), state = text.join(entry and words.submenu or nil, heading.key:lower()) },
    below = entry and {
      count = entry.count,
      cursor = entry.cursor,
      row = { name = text.clean(entry.text), state = entry.saves and characters(entry.saves) or entry.key:lower() },
    },
  }
end

opening.utterances = function(state, before)
  local out = list.utterances(state, before)
  if not state.below then return out end
  local same_heading = before and before.cursor == state.cursor
  for _, line in ipairs(list.utterances(state.below, same_heading and before.below or nil)) do
    out[#out + 1] = line
  end
  return out
end

return opening
