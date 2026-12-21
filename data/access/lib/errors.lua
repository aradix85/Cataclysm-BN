-- The game's error screen. What its two keys do has to be said here: no key of
-- ours works while it is open.
local config = require("../config")
local words = require("../words")
local text = require("./text")

local errors = {}

errors.utterances = function(report, before)
  if report == before then return { words.same_error, words.leave_error } end
  local first = text.clean(report:match("^[^\n]*"))
  if not text.is_speakable(first) then return { words.error, words.leave_error } end
  if #first <= config.error_length then return { words.error, text.sentence(first), words.leave_error } end
  local cut = first:sub(1, config.error_length):gsub("%s%S*$", "")
  return { words.error, text.sentence(cut), words.rest_in_log, words.leave_error }
end

return errors
