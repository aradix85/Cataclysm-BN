-- The layer: joins the game's hooks to the modules that find the words.
--
-- It is loaded twice: at the start of the program, in a state that lives as long
-- as the program (`access_is_boot`), and again in the state of every world.
local config = require("./config")
local words = require("./words")
local browse = require("./lib/browse")
local errors = require("./lib/errors")
local gather = require("./lib/gather")
local here = require("./lib/here")
local list = require("./lib/list")
local move = require("./lib/move")
local text = require("./lib/text")

local function say(lines)
  if #lines > 0 then gapi.speak(table.concat(lines, " ")) end
end

local function on(hook, answer) game.add_hook(hook, { priority = 100, fn = answer }) end

-- The screen that holds the keyboard: its entry in config.lua, and what was said.
local open = nil

for hook, entry in pairs(config.screens) do
  local module = require("./lib/" .. entry.speaks)
  local utterances = module.utterances or list.utterances
  on(hook, function(params)
    local before = open and open.entry == entry and open.state or nil
    local facts = entry.ask and gather[entry.ask](params) or params
    local state = module.state(facts, before, entry)
    say(utterances(state, before))
    open = { entry = entry, state = state }
  end)
end

-- The world waits for a key again.
on("on_play_input", function()
  if open and not open.entry.question then say({ words.closed }) end
  open = nil
end)

local last_report = nil
on("on_debugmsg", function(params)
  say(errors.utterances(params.text, last_report))
  last_report = params.text
end)

on("on_add_msg", function(params)
  local body = text.clean(params.text)
  if params.type ~= MsgType.debug and text.is_speakable(body) then say({ body }) end
end)

on("on_player_try_move", function(params) say(move.taken(gather.step(params))) end)

on("on_player_move_refused", function(params)
  if perception.move_cost_at(params.to) == 0 then say(move.refused(params.obstacle)) end
end)

-- Our own commands. Returning false tells the game that the key is answered.
local COMMANDS = {
  bn_access_surroundings = {
    name = words.key_here,
    list = function()
      local facts = gather.here()
      return here.title(facts.zone), here.rows(facts)
    end,
  },
  bn_access_places = {
    name = words.key_places,
    list = function() return words.known_places, here.places(perception.known_places()) end,
  },
}

for id, command in pairs(COMMANDS) do
  gapi.register_default_mode_action(id, command.name)
end

on("on_action", function(params)
  local command = COMMANDS[params.action]
  if not command then return end
  local title, rows = command.list()
  browse(title, rows, say)
  if #rows > 0 then open = { entry = {} } end
  return false
end)

if access_is_boot then
  -- A world's own state is built by the load it would announce, so this is said
  -- by the state that was there before.
  say({ words.boot })
  on("on_world_loading", function() say({ words.loading }) end)
else
  -- Loading a saved game brings the second hook twice.
  local said = false
  local function ready()
    if not said then say({ words.ready }) end
    said = true
  end
  on("on_game_started", ready)
  on("on_game_load", ready)
end
