-- Assertions for the layer's Lua, written in Lua. tests/bn_access_lua_test.cpp
-- runs every *_test.lua beside this file with this as the global `check`, and
-- fails a script that asserts nothing. A label says what the case proves.
local list = require("../../../data/access/lib/list")

-- A script has globals of its own, so this one goes into the shared table.
_G.check = { count = 0, failures = {} }

check.equal = function(actual, expected, label)
  check.count = check.count + 1
  if actual == expected then return end
  check.failures[#check.failures + 1] =
    ("%s\n    expected: %s\n    actual:   %s"):format(label, tostring(expected), tostring(actual))
end

local FIELDS = { name = true, state = true, place = true }

--- What a module says to one hook after another. The answer to the last one is
--- compared, so a case reads as the keys that were pressed.
check.reads = function(module, firings, expected, label, entry)
  local before, said = nil, nil
  for _, facts in ipairs(firings) do
    local state = module.state(facts, before, entry)
    -- Only list.lua puts a row in order, so a module may fill nothing else.
    for field in pairs(state.row or {}) do
      check.equal(FIELDS[field], true, "a row has a name, a state and a place, and not " .. field)
    end
    said = table.concat((module.utterances or list.utterances)(state, before), " ")
    before = state
  end
  check.equal(said, expected, label)
end
