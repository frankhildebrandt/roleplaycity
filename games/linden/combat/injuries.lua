-- The injuries of a figure as text for its profile: pairs of a name and a value in the order below, and only what there is.
-- Nothing in here passes while somebody is away, so every time is the one that was left.
local Needs = require("games.linden.economy.needs")
local Injuries = {most = 999999}
local causes = {wound = true, overdose = true, hunger = true}

local function number(value)
    return type(value) == "number" and value > 0 and value <= Injuries.most and ("%.17g"):format(value) or nil
end

local kinds = {
    number = {write = number, read = tonumber},
    flag = {write = function(value) return value == true and "1" or nil end, read = function() return true end},
    cause = {write = function(value) return causes[value] and value or nil end, read = tostring},
}

-- A remedy without its time or its strength cannot work.
local function works(remedy)
    return (number(remedy.levels) or number(remedy.times)) ~= nil and number(remedy.remaining) ~= nil
end

-- A name, the part of the player it belongs to and its kind. Append only, the order is part of saved profiles.
local fields = {
    {"wounds", nil, kinds.number},
    {"bleeding", "injury", kinds.number}, {"lasting", "injury", kinds.number}, {"dressed", "injury", kinds.flag},
    {"shot", "injury", kinds.number}, {"stab", "injury", kinds.number}, {"blow", "injury", kinds.number},
    {"levels", "relief", kinds.number}, {"relief", "relief", kinds.number, "remaining"},
    {"times", "remedy", kinds.number}, {"salve", "remedy", kinds.number, "remaining"},
    {"cause", "faint", kinds.cause}, {"served", "faint", kinds.flag}, {"doomed", "faint", kinds.number},
}
local byName = {}
for _, field in ipairs(fields) do byName[field[1]] = field end

-- A faint ends with the unconsciousness. The second result names a remedy that no profile can hold.
local function holder(player, part)
    if not part then return player end
    local owner = player[part]
    if part == "faint" and player.economy.rest == 0 then return end
    if (part == "relief" or part == "remedy") and owner and not works(owner) then return nil, part end
    return owner
end

-- Nothing for somebody healthy. A value that no profile can hold is left out and named as the second result.
function Injuries.encode(player)
    local words, wrong = {}, nil
    for _, field in ipairs(fields) do
        local name, part, kind, key = unpack(field)
        local owner, broken = holder(player, part)
        local value = owner and owner[key or name]
        local text = value and kind.write(value)
        if text then words[#words + 1] = name .. " " .. text
        elseif value or broken then wrong = "health " .. (broken or name) end
    end
    return #words > 0 and table.concat(words, " ") or nil, wrong
end

-- Whoever left unconscious comes back to the same countdown.
local function resume(player)
    local faint, rest = player.faint, player.economy.rest
    if faint then faint.lying = faint.served and math.max(0, Needs.rescue - rest) or 0 end
end

-- Read the text back into a player whose needs are already known. Whoever checks it encodes it again.
function Injuries.decode(player, text)
    for name, value in text:gmatch("(%l+) (%S+)") do
        local field = byName[name]
        if not field then return false end
        local _, part, kind, key = unpack(field)
        if part then player[part] = player[part] or {} end
        local owner = part and player[part] or player
        owner[key or name] = kind.read(value)
    end
    if player.wounds or player.faint and player.faint.cause == "wound" then player.injury = player.injury or {} end
    resume(player)
    return (not player.relief or works(player.relief)) and (not player.remedy or works(player.remedy))
end

return Injuries
