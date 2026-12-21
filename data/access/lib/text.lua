local text = {}

-- Only the colour tags go. Other angle brackets are the game's own words, such
-- as "< Go Back".
text.clean = function(s)
  local out = (s or ""):gsub("</?color[^>]*>", ""):gsub("%s+", " ")
  return (out:gsub("^ ", ""):gsub(" $", ""))
end

text.is_speakable = function(s) return s ~= nil and s:find("%w") ~= nil end

text.capital = function(s) return s:sub(1, 1):upper() .. s:sub(2) end

--- A heading the game draws in capitals, in ordinary letters.
text.calm = function(s)
  if s:find("%l") then return s end
  return text.capital(s:lower())
end

--- The speakable lines of a description, without any markup.
text.lines = function(s)
  local out = {}
  for line in ((s or "") .. "\n"):gmatch("([^\n]*)\n") do
    local plain = text.clean(line:gsub("<[^<>]*>", ""))
    if text.is_speakable(plain) then out[#out + 1] = plain end
  end
  return out
end

--- The parts that are there, with a comma between them.
text.join = function(...)
  local out = {}
  for i = 1, select("#", ...) do
    local part = select(i, ...)
    if text.is_speakable(part) then out[#out + 1] = part end
  end
  return table.concat(out, ", ")
end

--- A sentence of its own, unless the text already ends as one.
text.sentence = function(s) return s:find("[.!?]$") and s or s .. "." end

return text
