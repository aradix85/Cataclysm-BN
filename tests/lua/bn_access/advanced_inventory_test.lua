local advanced = require("../../../data/access/lib/advanced_inventory")

local function at(cursor, name, more)
  local params = {
    source = { area = "Inventory", vehicle = "" },
    destination = { area = "South West", vehicle = "" },
    count = 4,
    cursor = cursor,
    entry = { text = name, category = "", square = "" },
  }
  for key, value in pairs(more or {}) do
    params[key] = value
  end
  return params
end
local cart = { area = "South", vehicle = "shopping cart" }

check.reads(advanced, { at(1, "rock") }, "From inventory to southwest, 4 entries. rock, 1 of 4.", "The screen is a pair of places, in the same words as everywhere")
check.reads(advanced, { at(1, "rock", { source = cart }) }, "From shopping cart at south to southwest, 4 entries. rock, 1 of 4.", "The load of a vehicle names the vehicle and the way to it")
check.reads(advanced, { at(1, "rock"), at(1, "rock", { destination = cart }) }, "From inventory to shopping cart at south, 4 entries. rock, 1 of 4.", "Another place on either side is another screen")
check.reads(advanced, { at(1, "rock"), at(2, "coal", { entry = { text = "coal", category = "FUEL", square = "North East" } }) }, "Fuel. coal, northeast, 2 of 4.", "With all squares shown a row says which one it is on")
