-- The one way a screen is read.
--
-- A state has a title, a row, and what goes with them; a module only fills it.
--   id, title    what makes it the same screen as before
--   count,cursor how many rows and which one, absent where there is no list
--   group        the heading or region the row is under, said when it changes
--   row          name, state, place
--   notes        sentences about the row, said when they are new or the row is
--   answer       what the last key did, always said
--   help         said once, after everything else, on opening
local words = require("../words")
local text = require("./text")

local list = {}

local function size(count)
  if count == 0 then return words.no_entries end
  if count == 1 then return words.one_entry end
  return words.entries:format(count)
end

--- The order of a row, on every screen: name, state, place, position.
list.row = function(row, cursor, count)
  local position = cursor and words.position:format(cursor, count) or nil
  local name = text.is_speakable(row.name) and row.name or words.blank
  return text.sentence(text.join(name, row.state, row.place, position))
end

local function heading(state)
  local question = state.title:find("[.!?]$")
  return text.sentence(text.join(state.title, not question and state.count and size(state.count) or nil))
end

local function row_of(state) return state.row and list.row(state.row, state.cursor, state.count) or nil end

list.utterances = function(state, before)
  local out = {}
  local function add(s)
    if text.is_speakable(s) then out[#out + 1] = text.sentence(s) end
  end

  if before and (before.id ~= state.id or before.title ~= state.title) then before = nil end
  local moved = not before or row_of(state) ~= row_of(before)

  if not before then
    if state.title then out[#out + 1] = heading(state) end
  elseif state.count ~= before.count then
    add(text.capital(size(state.count)))
  end
  if not before or state.group ~= before.group then add(state.group) end
  if moved then add(row_of(state)) end

  local known = {}
  for _, note in ipairs(not moved and before.notes or {}) do
    known[note] = true
  end
  for _, note in ipairs(state.notes or {}) do
    if not known[note] then add(note) end
  end
  add(state.answer)
  if not before then add(state.help) end
  return out
end

return list
