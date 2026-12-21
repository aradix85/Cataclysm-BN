local prompt = require("../../../data/access/lib/prompt")

local options = { { id = "YES", name = "Yes" }, { id = "NO", name = "No" } }
local function ask(cursor) return { text = "You may be attacked! Proceed?", category = "YESNO", options = options, cursor = cursor } end
local function wait(line) return { text = line .. " Please wait", category = "", options = {} } end

check.reads(prompt, { ask(1) }, "You may be attacked! Proceed? Yes, 1 of 2.", "A question reads as every list: the question, then the answer it is on")
check.reads(prompt, { ask(1), ask(2) }, "No, 2 of 2.", "Moving says the other answer alone")
check.reads(prompt, { ask(1), ask(1) }, "", "A key it did not accept is silent")
check.reads(prompt, { wait("|") }, "Please wait.", "A message without answers is said as it is")
check.reads(prompt, { wait("|"), wait("/") }, "", "and the turning line in front of it is not news")
