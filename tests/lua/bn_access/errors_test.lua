local errors = require("../../../data/access/lib/errors")

local function say(report, before) return table.concat(errors.utterances(report, before), " ") end
local keys = " Space to continue, or I to ignore this error."

check.equal(say("Bad item id\nsrc/item.cpp:12"), "Error. Bad item id." .. keys, "An error says its first line and the two keys that work")
check.equal(say("Bad item id", "Bad item id"), "Same error again." .. keys, "The same one is not read twice")
check.equal(say("----"), "Error." .. keys, "Without words it still says what it is")
local long = say(("word "):rep(80))
check.equal(#long < 300, true, "A long report is cut")
check.equal(long:find("The rest is in the log.", 1, true) ~= nil, true, "and says where the rest is")
