local describe = require("../../../data/access/lib/describe")

local function at(target, text, signage) return { target = target, text = text, signage = signage or "" } end
local door = at("terrain", "This is a <info>door</info>.\n----\nSturdy.")

check.reads(describe, { door }, "Terrain. This is a door. Sturdy.", "The target is named, then its description")
check.reads(describe, { door, door }, "", "A key that shows the same is silent")
check.reads(describe, { door, at("creature", "") }, "No creature here.", "A target that is not there says so")
check.reads(describe, { at("furniture", "", "Keep out") }, "No furniture here. Sign: Keep out.", "A sign is read whatever the target")
