-- A list of our own, walked with the arrows. No time passes in it; any key it
-- does not know closes it.
local list = require("./list")

return function(title, rows, say)
  local ctxt = InputContext.new("BN_ACCESS_LIST")
  for _, action in ipairs({ "UP", "DOWN", "QUIT", "HELP_KEYBINDINGS" }) do
    ctxt:register_action(action)
  end

  local cursor, before = 1, nil
  while true do
    local state = { title = title, count = #rows, cursor = rows[cursor] and cursor, row = rows[cursor] }
    say(list.utterances(state, before))
    before = state
    if #rows == 0 then return end

    local action = ctxt:handle_input()
    if action == "UP" then
      cursor = (cursor - 2) % #rows + 1
    elseif action == "DOWN" then
      cursor = cursor % #rows + 1
    elseif action ~= "HELP_KEYBINDINGS" then
      return
    end
  end
end
