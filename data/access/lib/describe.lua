-- The full description of what is on a square, one target at a time.
local words = require("../words")
local text = require("./text")

local describe = {}

describe.state = function(params)
  local notes = text.lines(params.text)
  local title = #notes > 0 and words.target[params.target] or words.no_target[params.target]
  local signage = text.clean(params.signage)
  if signage ~= "" then notes[#notes + 1] = words.sign:format(signage) end
  return { title = title, notes = notes }
end

return describe
