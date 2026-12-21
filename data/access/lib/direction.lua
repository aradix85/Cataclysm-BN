-- "Close where?" A key that does not answer brings the question again.
local words = require("../words")
local text = require("./text")

local direction = {}

direction.state = function(params) return { question = text.clean(params.text), vertical = params.vertical } end

direction.utterances = function(state, before)
  if state.question == "" then return {} end
  if before and before.question == state.question then return { state.question } end
  return { state.question, state.vertical and words.direction_key_vertical or words.direction_key }
end

return direction
