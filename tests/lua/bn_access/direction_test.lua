local direction = require("../../../data/access/lib/direction")

local function ask(text, vertical) return { text = text, vertical = vertical or false } end

check.reads(direction, { ask("Close where?") }, "Close where? Direction key.", "The question, then what answers it")
check.reads(direction, { ask("Jump where?", true) }, "Jump where? Direction key, or up or down.", "Where up and down answer too, that is said")
check.reads(direction, { ask("Close where?"), ask("Close where?") }, "Close where?", "A key that does not answer brings the question again, without the keys")
check.reads(direction, { ask("") }, "", "Without a question there is nothing to say")
