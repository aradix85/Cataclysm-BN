local morale = require("../../../data/access/lib/morale")

local rows = { { text = "Total positive morale", value = "+20" }, { text = "Enjoyed a hot meal", value = "70%" } }
local function after(action) return { title = "Morale", total = "+12", rows = rows, summary = { { text = "Pain level", value = "-8" } }, action = action } end

check.reads(morale, { after("") }, "Morale, Total morale +12, 2 entries. Total positive morale, +20, 1 of 2. Pain level -8.", "The total, the first row, and the figures below the list")
check.reads(morale, { after(""), after("DOWN") }, "Enjoyed a hot meal, 70%, 2 of 2.", "The arrows walk a list on which the game selects nothing")
check.reads(morale, { after(""), after("UP") }, "Enjoyed a hot meal, 70%, 2 of 2.", "and go round at the top")
check.reads(morale, { after(""), after("DOWN"), after("DOWN") }, "Total positive morale, +20, 1 of 2.", "as at the bottom")
check.reads(morale, { after(""), after("LEFT") }, "", "Another key moves nothing")
check.reads(morale, { { title = "Morale", total = "0", rows = {}, summary = {}, action = "" } }, "Morale, Total morale 0, no entries.", "Without rows it says so")
