local words = require("./words")

return {
  -- Which module speaks for which hook. `ask` names what gather.lua adds to it.
  -- `category` says what a row's category is: the heading it is under, or its state.
  -- A `question` closes with an answer, so the world is not announced after it.
  screens = {
    on_uilist = { speaks = "menu" },
    on_inventory = { speaks = "inventory" },
    on_advanced_inventory = { speaks = "advanced_inventory" },
    on_keybindings = { speaks = "keybindings" },
    on_main_menu = { speaks = "opening" },
    on_overmap = { speaks = "overmap" },
    on_nearby_items = { speaks = "nearby", title = words.things_near, category = "group" },
    on_nearby_monsters = { speaks = "nearby", title = words.creatures_near, category = "state" },
    on_description = { speaks = "describe" },
    on_morale = { speaks = "morale" },
    on_look_around = { speaks = "look", ask = "square" },
    on_query_popup = { speaks = "prompt", question = true },
    on_direction_prompt = { speaks = "direction", question = true },
  },

  -- Steps: how far a room is measured, and how much further a place must run
  -- than she has seen before that side counts as unexplored.
  room_reach = 12,
  unexplored_margin = 6,

  -- Letters of the game's error report that are read out.
  error_length = 200,
}
