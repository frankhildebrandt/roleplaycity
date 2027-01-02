-- Rows of text for the files. Valid text never contains a control character, so tab and line break separate safely.
local Text = require("games.linden.social.text")
-- One message holds at most 16 KB, so long lists end early.
local Wire = {most = 14000}

function Wire.split(text, mark)
    local parts = {}
    for part in (text .. mark):gmatch("([^" .. mark .. "]*)" .. mark) do parts[#parts + 1] = part end
    return parts
end

function Wire.row(...)
    local parts = {...}
    for i = 1, #parts do parts[i] = tostring(parts[i]) end
    return table.concat(parts, "\t")
end

-- The first rows that fit into one message.
function Wire.fit(rows)
    local size = 0
    for i, row in ipairs(rows) do
        size = size + #row + 1
        if size > Wire.most then return {unpack(rows, 1, i - 1)} end
    end
    return rows
end

-- Read a comma separated list. Every part must pass the check and may appear once.
function Wire.list(text, most, check)
    local list, seen = {}, {}
    if text == "" then return list end
    for _, part in ipairs(Wire.split(text, ",")) do
        if seen[part] or #list == most or not check(part) then return end
        list[#list + 1], seen[part] = part, true
    end
    return list
end

local capitals = {["Ä"] = "ä", ["Ö"] = "ö", ["Ü"] = "ü"}

-- Lower case for searching, including the German umlauts.
function Wire.fold(text)
    return (text:lower():gsub("\195[\132\150\156]", capitals))
end

-- Whether a field that should hold a number has a whole one within these limits.
function Wire.whole(number, least, most)
    return number ~= nil and number % 1 == 0 and number >= least and number <= most
end

function Wire.optional(text, limit)
    return text == "" or Text.valid(text, limit)
end

return Wire
