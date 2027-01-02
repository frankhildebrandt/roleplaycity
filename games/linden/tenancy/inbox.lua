-- What the server told about everything the city rents out. `city` holds the state of every rented flat, garage and
-- container by its id, "locked" or "open". `keys` holds those somebody has a key to, `mine` marks the own contracts.
-- `waiting` lists what waits at the City Hall, and `rings` the visitors at the door.
local Cupboard = require("games.linden.tenancy.cupboard")
local Units = require("games.linden.tenancy.units")
local Wire = require("games.linden.records.wire")
-- `most` is how many of the things at the City Hall the inventory lists at once.
local Homes = {actions = {}, most = 5}
Homes.__index = Homes

Homes.reasons = {
    over = "Der Mietvertrag ist abgelaufen.", contact = "Dieser Kontakt ist nicht erreichbar.",
    near = "Ihr müsst euch sehen und nah beieinander stehen.", keys = "Mehr Schlüssel gibt es dafür nicht.",
    gone = "Das hat sich schon erledigt.", wait = "Bitte kurz warten.", cuffed = "Mit Handschellen geht das nicht.",
    offline = "Die Stadt kann das gerade nicht eintragen. Versuch es später noch einmal.",
    invalid = "Das geht gerade nicht.",
}

function Homes.new()
    return setmetatable({city = {}, keys = {}, rings = {}, waiting = {}}, Homes)
end

-- The text for the time that is left, in days and for the last two in hours.
function Homes.left(entry)
    local minutes = math.max(0, math.floor((entry.ends - clock.now()) / 60))
    if minutes < 60 then return minutes == 1 and "1 Minute" or minutes .. " Minuten" end
    local hours = math.floor(minutes / 60)
    if hours < 48 then return hours == 1 and "1 Stunde" or hours .. " Stunden" end
    return math.floor(hours / 24) .. " Tage"
end

local function name(id)
    local unit = Units.get(id)
    return unit and Units.name(unit) or "Mietvertrag"
end

local function read(line)
    local parts = Wire.split(line, "\t")
    local unit = Units.get(parts[1])
    if not unit then return end
    local entry = {unit = unit, mine = parts[2] == "1", holders = {}}
    if entry.mine then entry.ends = clock.now() + (tonumber(parts[3]) or 0) end
    for i = 4, #parts do
        if parts[i]:match("^%d+$") then entry.holders[#entry.holders + 1] = parts[i] end
    end
    return entry
end

local actions = {}

function actions.city(homes) homes.city = {} end

function actions.units(homes, detail)
    for id, state in detail:gmatch("([^\t\n]+)\t(%l+)") do homes.city[id] = state ~= "free" and state or nil end
end

function actions.mine(homes, detail)
    homes.keys = {}
    for line in detail:gmatch("[^\n]+") do
        local entry = read(line)
        if entry then homes.keys[entry.unit.id] = entry end
    end
end

function actions.waiting(homes, detail)
    homes.waiting = {}
    for line in detail:gmatch("[^\n]+") do
        local parts = Wire.split(line, "\t")
        -- The place itself may have disappeared with an update.
        local unit = parts[3] and Units.get(parts[2])
        if parts[3] then
            homes.waiting[#homes.waiting + 1] = {key = parts[1], id = parts[2] .. " " .. parts[3],
                name = Cupboard.title(parts[3]) .. (unit and ", " .. Units.name(unit) or "")}
        end
    end
end

-- The bell sounds like a message, so it is heard with the phone in the pocket.
function actions.ring(homes, detail, inbox)
    local ticket, id, person = detail:match("^(%d+) (%S+) (.+)$")
    if not ticket then return end
    table.insert(homes.rings, 1, {ticket = ticket, id = id, name = person})
    inbox:notify("Es klingelt", person .. " · " .. name(id), "homes")
    inbox.alert.alarm = true
end

function actions.quiet(homes, ticket)
    for i, ring in ipairs(homes.rings) do if ring.ticket == ticket then table.remove(homes.rings, i) return end end
end

local notes = {
    rang = "Du hast geklingelt", admitted = "Die Tür ist offen", refused = "Gerade kein Besuch",
    unanswered = "Niemand öffnet", given = "Schlüssel erhalten", lost = "Dein Schlüssel passt nicht mehr",
}

function actions.note(_, detail, inbox)
    local word, id = detail:match("^(%l+) (%S+)$")
    if notes[word] then inbox:notify(notes[word], name(id), "homes") end
end

function actions.due(_, detail, inbox)
    local left, id = detail:match("^(%d+) (%S+)$")
    if not left then return end
    inbox:notify("Miete läuft ab", ("%s · Noch %s"):format(name(id), Homes.left({ends = clock.now() + left})), "homes")
end

function actions.ended(_, id, inbox)
    inbox:notify("Mietvertrag abgelaufen", name(id), "homes")
end

function actions.done(homes, verb)
    homes.reply = {done = verb}
end

function actions.refused(homes, reason)
    homes.reply = {reason = Homes.reasons[reason] or Homes.reasons.invalid}
end

function Homes.actions.homes(inbox, detail)
    local verb, rest = detail:match("^(%l+)%s?(.*)$")
    if actions[verb] then actions[verb](inbox.homes, rest, inbox) end
end

-- The own contracts, the one that ends first at the top.
function Homes:contracts()
    local list = {}
    for _, entry in pairs(self.keys) do if entry.mine then list[#list + 1] = entry end end
    table.sort(list, function(a, b)
        if a.ends ~= b.ends then return a.ends < b.ends end
        return a.unit.id < b.unit.id
    end)
    return list
end

-- The stores in front that open to this person, and how far away they are: every cupboard at home and every shelf of a
-- garage or a container with its key, or at the City Hall whatever waits there. `key` is the name the server knows it by.
function Homes:stores(world, player)
    if Cupboard.collects(player) then
        return {unpack(self.waiting, 1, Homes.most)}, 0
    end
    if not next(self.keys) then return {} end
    local list, unit, place, distance = {}, Cupboard.near(world, player)
    if not unit or not self.keys[unit.id] then return list end
    for i, part in ipairs(Cupboard.parts(unit, place)) do
        list[i] = {key = "cupboard-" .. i, id = unit.id .. " " .. part, name = Cupboard.title(part)}
    end
    return list, distance
end

-- What needs attention: visitors at the door and every contract that runs out within three days.
function Homes:badge()
    local count = #self.rings
    for _, entry in ipairs(self:contracts()) do if entry.ends - clock.now() <= 72*3600 then count = count + 1 end end
    return count
end

return Homes
