-- What the own client knows about first aid: the running measure, the last findings and a short remark.
local Measures = require("games.linden.aid.measures")
local Inbox = {}
local reasons = {
    moved = "Hilfe abgebrochen", gone = "Die Person ist zu weit weg", far = "Die Person ist zu weit weg",
    fine = "Hier ist das gerade nicht nötig", taken = "Jemand hilft bereits", busy = "Gerade nicht möglich",
    item = "Dir fehlt das Material", ward = "Das geht nur in der Klinik", changed = "Hilfe nicht abgeschlossen",
    locked = "Der Wagen ist abgeschlossen", room = "Hier ist kein Platz für die Trage",
    full = "Kein Platz in den Taschen der Person",
    left = "Die Hilfe wurde unterbrochen",
}
local results = {
    stanch = "Blutung gestillt", bandage = "Verband angelegt", defi = "Die Person ist wieder bei Bewusstsein",
    detox = "Überdosis behandelt", treat = "Wunden versorgt",
    litter = "Die Person liegt auf der Trage",
}
local causes = {wound = true, overdose = true, hunger = true, unknown = true, danger = true, effect = true, dead = true}
local states = {ok = true, item = true, ward = true}
local actions = {}

local function remark(inbox, text)
    inbox.aidNote = {text = text, untilTime = clock.now() + 3}
end

function actions.begin(inbox, data)
    local id, seconds = data:match("^(%a+) (%d%d?)$")
    local measure = Measures[id]
    if type(measure) ~= "table" or tonumber(seconds) ~= measure.seconds then return end
    inbox.aid, inbox.aidNote, inbox.findings = {measure = measure, from = clock.now()}, nil, nil
end

-- Somebody works on the own figure. The time is not known, since a look does not announce itself.
function actions.from(inbox, id)
    if type(Measures[id]) == "table" then inbox.aid = {measure = Measures[id], from = clock.now(), patient = true} end
end

function actions.done(inbox, id)
    inbox.aid = nil
    local measure = Measures[id]
    local text = type(measure) == "table" and measure.grants and "Rezept ausgestellt" or results[id]
    if text then remark(inbox, text) end
end

function actions.stop(inbox, reason)
    if reason == "over" or reasons[reason] then inbox.aid = nil end
    if reasons[reason] then remark(inbox, reasons[reason]) end
end

function actions.patient(inbox, data)
    local id, awake, level, bleeding, dressed, lasting, cause, shot, stab, blow, list =
        data:match("^(%d%d?%d?) ([01]) ([0-3]) ([01]) ([01]) ([01]) (%S+) (%d) (%d) (%d) (%S+)$")
    if not id or cause ~= "-" and not causes[cause] then return end
    local offers = {}
    if list ~= "-" then
        for entry in list:gmatch("[^,]+") do
            local name, state = entry:match("^(%a+):(%a+)$")
            if type(Measures[name]) ~= "table" or not states[state] then return end
            offers[#offers+1] = {measure = Measures[name], state = state}
        end
    end
    inbox.findings = {
        id = tonumber(id), awake = awake == "1", level = tonumber(level), bleeding = bleeding == "1", dressed = dressed == "1",
        lasting = lasting == "1", cause = cause ~= "-" and cause or nil,
        shot = tonumber(shot), stab = tonumber(stab), blow = tonumber(blow), offers = offers,
    }
end

function Inbox.receive(inbox, data)
    local action, detail = data:match("^(%a+) (.+)$")
    if actions[action] then actions[action](inbox, detail) end
end

return Inbox
