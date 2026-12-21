local look = require("../../../data/access/lib/look")

local function at(dx, dy, more)
  local square = { sight = "clear", peeking = false, name = "grass", area = "forest", sensed = {}, sound = "", items = 0, dx = dx, dy = dy, dz = 0 }
  for key, value in pairs(more or {}) do
    square[key] = value
  end
  return square
end

check.reads(look, { at(0, 0) }, "Look around. Forest. grass, here.", "The cursor opens on her own square, in the region it lies in")
check.reads(look, { at(0, 0), at(4, -2, { name = "wooden door" }) }, "wooden door, 2 north, 4 east.", "A step says the square: name first, then both axes")
check.reads(look, { at(0, 0), at(1, 0, { area = "cabin" }) }, "Cabin. grass, 1 east.", "Another region is said before the square")
check.reads(look, { at(0, 0), at(1, 0, { creature = "zombie" }) }, "zombie on grass, 1 east.", "A creature comes before the ground under it")
check.reads(look, { at(0, 0), at(1, 0, { items = 3, sound = "a moan" }) }, "grass, 1 east. 3 items. Sound: a moan.", "What lies and what sounds there follow the square")
check.reads(look, { at(0, 0), at(6, 0, { sight = "dark", creature = "zombie", items = 3 }) }, "darkness, 6 east.", "A square she cannot make out says that and nothing it hides")
check.reads(look, { at(0, 0), at(6, 0, { sight = "dark", sensed = { "You see a figure." } }) }, "darkness, 6 east. You see a figure.", "What she senses in another way is said in the game's words")
check.reads(look, { at(0, 0), at(1, 0, { name = "" }) }, "nothing, 1 east.", "A square without a name still answers")
