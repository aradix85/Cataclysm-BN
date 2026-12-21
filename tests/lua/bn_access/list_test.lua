local list = require("../../../data/access/lib/list")

check.equal(
  list.row({ name = "zombie", state = "hostile", place = "5 north" }, 1, 2),
  "zombie, hostile, 5 north, 1 of 2.",
  "The order of a row is name, state, place, position"
)
check.equal(list.row({ name = "---" }, 2, 3), "blank, 2 of 3.", "A drawn line still answers the key that reached it")

local screen = { state = function(facts) return facts end }
local function at(cursor, more)
  local state = { title = "Tools", count = 3, cursor = cursor, group = "Sharp", row = { name = "tool " .. cursor } }
  for key, value in pairs(more or {}) do
    state[key] = value
  end
  return state
end

check.reads(screen, { at(1) }, "Tools, 3 entries. Sharp. tool 1, 1 of 3.", "Opening says the name, the number of rows, the heading and the row")
check.reads(screen, { at(1), at(2) }, "tool 2, 2 of 3.", "Moving says the row alone")
check.reads(screen, { at(1), at(1) }, "", "A key that changed nothing is silent")
check.reads(screen, { at(1), at(2, { group = "Blunt" }) }, "Blunt. tool 2, 2 of 3.", "A heading is said when it changes")
check.reads(screen, { at(1), at(1, { count = 1 }) }, "1 entry. tool 1, 1 of 1.", "A filter answers with what is left")
check.reads(screen, { at(1), { title = "Tools", count = 0 } }, "No entries.", "A filter that leaves nothing says so")
check.reads(screen, { at(1), at(1, { title = "Books" }) }, "Books, 3 entries. Sharp. tool 1, 1 of 3.", "Another screen opens again, also with the same rows")
check.reads(screen, { at(1), at(1, { notes = { "2 items" } }) }, "2 items.", "A new note is said without its row")
check.reads(screen, { at(1, { notes = { "2 items" } }), at(1, { notes = { "2 items" } }) }, "", "A note is not repeated")
check.reads(screen, { at(1, { notes = { "2 items" } }), at(2, { notes = { "2 items" } }) }, "tool 2, 2 of 3. 2 items.", "On another row it is news again")
check.reads(screen, { at(1, { answer = "No route" }), at(1, { answer = "No route" }) }, "No route.", "The answer to a key is said every time")
check.reads(screen, { at(1, { help = "Press x" }), at(2, { help = "Press x" }) }, "tool 2, 2 of 3.", "Help is said on opening only")
check.reads(screen, { { title = "Proceed?", count = 2, cursor = 1, row = { name = "Yes" } } }, "Proceed? Yes, 1 of 2.", "A question is not counted")
