-- What the own client knows about the fate of figures: the flag and the end of the own one, and for the project leadership
-- the list and the log.
local Register = require("games.linden.fate.register")
local Wire = require("games.linden.records.wire")
local Inbox = {}
Inbox.refusals = {
    rights = "Das darf nur die Projektleitung.", wait = "Bitte kurz warten.", gone = "Diese Nummer gibt es nicht mehr.",
    reason = "Die Begründung fehlt oder ist zu lang.", dead = "Die Figur ist schon verstorben.",
    changed = "Jemand war schneller. Die Liste ist jetzt aktuell.", error = "Die Datenbank antwortet nicht. Nichts geändert.",
    invalid = "Prüfe deine Eingaben.",
}
Inbox.results = {flagged = "Flag gesetzt.", lifted = "Flag entfernt."}
local actions = {}

function actions.flag(inbox, value)
    inbox.permadeath = value == "1" or nil
    if value == "1" then inbox:notify("Permadeath-Flag gesetzt", "Nach einer schweren Verletzung kann deine Figur sterben", "home")
    else inbox:notify("Permadeath-Flag entfernt", "Deine Figur ist wieder sicher", "home") end
end

function actions.dead(inbox)
    inbox.dead, inbox.ending, inbox.aid = {at = clock.now()}, nil, nil
    inbox.paused = inbox.paused or clock.now()
end

function actions.failed(inbox)
    inbox.ending = {note = "Das hat nicht geklappt. Entscheide dich bitte noch einmal.", at = clock.now(), row = 1}
end

local function person(line)
    local number, account, state, here, at, author, reason, name = unpack(Wire.split(line, "\t"))
    return {number = number, account = account, state = tonumber(state), here = here == "1", at = tonumber(at),
            author = author, reason = reason, name = name}
end

-- The head line of an answer repeats the request, so that a late one cannot replace a newer one.
local function answer(lines, read)
    local first, request = unpack(Wire.split(table.remove(lines, 1), "\t"))
    local rows = {}
    for i, line in ipairs(lines) do rows[i] = read(line) end
    return {count = tonumber(first), request = request, rows = rows}
end

function actions.list(inbox, _, lines) inbox.figures = answer(lines, person) end

function actions.log(inbox, _, lines)
    inbox.fates = answer(lines, function(line) return Register:read(line) end)
end

function actions.done(inbox, deed) inbox.verdict = {text = Inbox.results[deed], done = true} end
function actions.refused(inbox, reason) inbox.verdict = {text = Inbox.refusals[reason] or "Nicht verfügbar."} end

function Inbox.receive(inbox, data)
    local lines = Wire.split(data, "\n")
    local action, detail = table.remove(lines, 1):match("^(%a+) ?(.*)$")
    if actions[action] then actions[action](inbox, detail, lines) end
end

return Inbox
