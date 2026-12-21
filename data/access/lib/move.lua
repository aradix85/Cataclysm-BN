-- What a step meets.
local words = require("../words")
local text = require("./text")
local list = require("./list")

local move = {}

move.taken = function(step)
  local out = {}
  if step.area then out[#out + 1] = text.sentence(text.capital(step.area)) end
  if step.ground then out[#out + 1] = text.sentence(step.ground) end
  return out
end

move.refused = function(obstacle) return { list.row({ name = obstacle, state = words.blocked }) } end

return move
