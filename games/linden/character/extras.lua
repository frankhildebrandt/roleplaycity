-- What a profile can say behind the closet: one line per part, "@name text", in the order below. A figure without any of it
-- keeps the record that older servers read.
local Extras = {}

-- Append only. `encode(player)` returns the text or nothing, and a second value names a field that had to be left out.
-- `decode(player, text)` tells whether the text made sense.
local parts = {
    {"health", require("games.linden.combat.injuries")},
    {"line", require("games.linden.character.lineage")},
    {"dead", require("games.linden.character.succession")},
}

function Extras.encode(player)
    local lines, wrong = {}, nil
    for _, part in ipairs(parts) do
        local name, codec = unpack(part)
        local text, reason = codec.encode(player)
        if text then lines[#lines + 1] = "@" .. name .. " " .. text .. "\n" end
        wrong = wrong or reason
    end
    return table.concat(lines), wrong
end

-- No other line of a profile starts with this sign.
function Extras.split(data)
    local at = data:find("\n@", 1, true)
    if not at then return data, "" end
    return data:sub(1, at), data:sub(at + 1)
end

-- Only text that would be written the same way again is complete and in order.
function Extras.decode(player, text)
    for _, part in ipairs(parts) do
        local name, codec = unpack(part)
        local own = ("\n" .. text):match("\n@" .. name .. " ([^\n]+)\n")
        if own and not codec.decode(player, own) then return false end
    end
    return Extras.encode(player) == text
end

return Extras
