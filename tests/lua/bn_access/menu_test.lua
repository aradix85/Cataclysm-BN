local menu = require("../../../data/access/lib/menu")

local function at(cursor, entry, more)
  local params = { category = "UILIST", title = "", text = "MAIN MENU", count = 16, cursor = cursor, entry = entry }
  for key, value in pairs(more or {}) do
    params[key] = value
  end
  return params
end
local save = { text = "<color_white>Save</color>", column = "", enabled = true }
local options = { text = "Options...", column = "", enabled = true }

check.reads(menu, { at(1, save) }, "Main menu, 16 entries. Save, 1 of 16.", "A menu says its name, its size and the row it is on")
check.reads(menu, { at(1, save), at(2, options) }, "Options, submenu, 2 of 16.", "The dots after a name mean that Enter opens another menu")
check.reads(menu, { at(1, save), at(1, { text = "Save", column = "On", enabled = true }) }, "Save, On, 1 of 16.", "A row that rewrites itself is said again")
check.reads(menu, { at(1, save), at(3, { text = "Eat", column = "", enabled = false }) }, "Eat, unavailable, 3 of 16.", "What cannot be chosen says so before its position")
check.reads(menu, { at(1, save, { title = "Vehicle", text = "Controls" }) }, "Vehicle, Controls, 16 entries. Save, 1 of 16.", "A menu with two headings says both")
check.reads(menu, { at(1, save), at(1, save, { category = "OTHER" }) }, "Main menu, 16 entries. Save, 1 of 16.", "A menu behind the same words is another menu")
