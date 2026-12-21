-- The look cursor. What it may name is decided in gather.lua.
local words = require("../words")
local text = require("./text")
local place = require("./place")

local look = {}

look.state = function(square)
  local clear = square.sight == "clear"
  local ground = text.is_speakable(square.name) and square.name or words.nothing
  local name = words.sight[square.sight] or ground
  if clear and square.creature then name = words.creature_on:format(square.creature, ground) end

  local notes = {}
  for _, sensed in ipairs(square.sensed) do
    notes[#notes + 1] = text.clean(sensed)
  end
  if clear and square.items > 0 then
    notes[#notes + 1] = square.items == 1 and words.one_item or words.items:format(square.items)
  end
  if text.is_speakable(square.sound) then notes[#notes + 1] = words.sound:format(square.sound) end

  return {
    title = square.peeking and words.peek or words.look,
    group = text.capital(square.area),
    row = { name = name, place = place.at_cursor(square) },
    notes = notes,
  }
end

return look
