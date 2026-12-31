-- What the server told the workshop app. The answer to a change is a new table each time, so a screen can wait for it.
local Logbook = require("games.linden.garage.logbook")
local Wire = require("games.linden.records.wire")
local Garage = {actions = {}}
Garage.__index = Garage

Garage.reasons = {
    rights = "Dafür fehlt dir die Berechtigung.", changed = "Der Wagen wurde inzwischen umgebaut. Bitte erneut prüfen.",
    space = "Kein Platz für den Aufbau. Bitte umparken.", invalid = "Das geht bei diesem Fahrzeug nicht.",
    far = "Du bist zu weit vom Wagen entfernt.", busy = "Der Wagen muss stehen.", same = "Hier gibt es nichts zu tun.",
    gone = "Der Wagen ist nicht mehr da.", wait = "Bitte kurz warten.",
}

function Garage.new()
    return setmetatable({answers = {}}, Garage)
end

local actions = {}

function actions.role(garage, detail)
    local role, log = detail:match("^(%l+)( ?l?o?g?)$")
    garage.role, garage.reads = role, log == " log"
end

function actions.done(garage, verb)
    garage.reply, garage.answers = {done = verb, at = clock.now()}, {}
end

function actions.refused(garage, reason)
    garage.reply = {reason = Garage.reasons[reason] or Garage.reasons.invalid, at = clock.now()}
end

-- A log is kept under the words it was asked with.
function actions.log(garage, detail)
    local lines = Wire.split(detail, "\n")
    local place, more = table.remove(lines, 1):match("^(.+) ([01])$")
    if not place then return end
    for i, line in ipairs(lines) do lines[i] = Logbook:read(line) end
    garage.answers[place] = {rows = lines, more = more == "1"}
end

function Garage.actions.garage(inbox, detail)
    local verb, rest = detail:match("^(%l+) (.+)$")
    if actions[verb] then actions[verb](inbox.garage, rest) end
end

return Garage
