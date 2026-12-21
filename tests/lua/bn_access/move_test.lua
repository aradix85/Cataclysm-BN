local move = require("../../../data/access/lib/move")

local function say(lines) return table.concat(lines, " ") end

check.equal(say(move.taken({})), "", "A step on the same ground in the same region is silent")
check.equal(say(move.taken({ ground = "wooden floor" })), "wooden floor.", "New ground is named")
check.equal(say(move.taken({ ground = "wooden floor", area = "cabin" })), "Cabin. wooden floor.", "and a new region before it")
check.equal(say(move.refused("wall")), "wall, blocked.", "A refused step names what stopped it")
