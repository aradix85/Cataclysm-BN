local config = require("../../../data/access/config")
local list = require("../../../data/access/lib/list")

local count = 0
for hook, entry in pairs(config.screens) do
  count = count + 1
  local module = require("../../../data/access/lib/" .. entry.speaks)
  check.equal(type(module.state), "function", hook .. " has a module that makes a state of it")
  check.equal(type(module.utterances or list.utterances), "function", hook .. " has something that puts it into words")
end
check.equal(count > 0, true, "The table of screens is not empty")
