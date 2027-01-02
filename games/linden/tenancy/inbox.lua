-- What the server told about the flats of the city. `city` holds the state of every rented flat by its id, "locked" or
-- "open". `keys` holds the flats somebody has a key to, `own` is the one they rent. `stored` tells that things wait at the
-- City Hall, and `rings` lists the visitors at the door.
local Cupboard = require("games.linden.tenancy.cupboard")
local Spot = require("games.linden.tenancy.spot")
local Stock = require("games.linden.klint.homes.stock")
local Wire = require("games.linden.records.wire")
local Homes = {actions = {}}
Homes.__index = Homes

Homes.reasons = {
    over = "Der Mietvertrag ist abgelaufen.", contact = "Dieser Kontakt ist nicht erreichbar.",
    near = "Ihr müsst euch sehen und nah beieinander stehen.", keys = "Mehr Schlüssel gibt es für diese Wohnung nicht.",
    gone = "Das hat sich schon erledigt.", wait = "Bitte kurz warten.", cuffed = "Mit Handschellen geht das nicht.",
    offline = "Die Stadt kann das gerade nicht eintragen. Versuch es später noch einmal.",
    invalid = "Das geht gerade nicht.",
}

function Homes.new()
    return setmetatable({city = {}, keys = {}, rings = {}}, Homes)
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
    local unit = Stock.all() and Stock.units[id]
    return unit and Spot.name(unit) or "Wohnung"
end

local function read(line)
    local parts = Wire.split(line, "\t")
    local unit = Stock.all() and Stock.units[parts[1]]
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
    homes.stored, homes.keys, homes.own = detail:sub(1, 1) == "1", {}, nil
    for line in detail:sub(2):gmatch("[^\n]+") do
        local entry = read(line)
        if entry then
            homes.keys[entry.unit.id] = entry
            if entry.mine then homes.own = entry end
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

function actions.due(homes, _, inbox)
    if homes.own then
        inbox:notify("Miete läuft ab", "Noch " .. Homes.left(homes.own) .. " · Verlängern in der App Wohnen", "homes")
    end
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

-- How far away the cupboard in front is, if it opens to this person: at home with a key, or at the City Hall without one.
function Homes:cupboard(world, player)
    if self.stored and Cupboard.collects(player) then return 0 end
    if not next(self.keys) then return end
    local unit, distance = Cupboard.near(world, player)
    if unit and self.keys[unit.id] then return distance end
end

-- What needs attention: visitors at the door, and a contract that runs out within three days.
function Homes:badge()
    return #self.rings + (self.own and self.own.ends - clock.now() <= 72*3600 and 1 or 0)
end

return Homes
