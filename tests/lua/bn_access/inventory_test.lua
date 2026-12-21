local inventory = require("../../../data/access/lib/inventory")

local function at(cursor, name, more)
  local entry = { text = name, category = "WEAPONS", where = "character", denial = "", enabled = true, marked = 0 }
  for key, value in pairs(more or {}) do
    entry[key] = value
  end
  return { title = "Wield item", count = 3, cursor = cursor, entry = entry }
end

check.reads(inventory, { at(1, "knife") }, "Wield item, 3 entries. Weapons. knife, 1 of 3.", "Opening says the screen, the heading and the row")
check.reads(inventory, { at(1, "knife"), at(2, "rock") }, "rock, 2 of 3.", "Within a heading only the row is said")
check.reads(inventory, { at(1, "knife"), at(2, "cola", { category = "FOOD 1N", where = "map" }) }, "Food 1 north, on the ground. cola, 2 of 3.", "What lies elsewhere says where, once")
check.reads(inventory, { at(1, "knife"), at(2, "piano", { denial = "Too heavy", enabled = false }) }, "piano, Too heavy, 2 of 3.", "The game's own reason stands for unavailable")
check.reads(inventory, { at(1, "knife"), at(2, "box", { enabled = false }) }, "box, unavailable, 2 of 3.", "Without a reason the word itself is said")
check.reads(inventory, { at(1, "knife"), at(1, "knife", { marked = 2 }) }, "knife, 2 marked, 1 of 3.", "Marking is heard")
check.reads(inventory, { { title = "Consume item", count = 0 } }, "Consume item, no entries.", "An empty screen says so")
