local keybindings = require("../../../data/access/lib/keybindings")

local function at(cursor, name, column, scope, picking)
  return {
    category = "DEFAULTMODE",
    title = "Keybindings",
    count = 74,
    cursor = cursor,
    picking = picking or false,
    keys = { add_local = "+", add_global = "=", remove = "-" },
    entry = { text = name, column = column, scope = scope, letter = "c" },
  }
end

check.reads(
  keybindings,
  { at(1, "Wield", "w", "global") },
  "Keybindings, 74 entries. Wield, w, everywhere, 1 of 74. Press + to add a key here, = to add it everywhere, - to remove one.",
  "Opening ends with the keys that change something, as they are bound now"
)
check.reads(keybindings, { at(1, "Wield", "w", "global"), at(2, "Close", "c", "local") }, "Close, c, this screen only, 2 of 74.", "A key says how far it reaches")
check.reads(keybindings, { at(1, "Wield", "w", "global"), at(3, "Compare", "Unbound globally!") }, "Compare, no key, 3 of 74.", "Without a key it says that, and not the words of the drawing")
check.reads(keybindings, { at(1, "Wield", "w", "global"), at(1, "Wield", "w", "global", true) }, "Wield, c, 1 of 74.", "While a key is being changed a row answers with the letter that picks it")
