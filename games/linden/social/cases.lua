-- The hotlines as a phone sees them: who can be reached, the open messages for those who signed on, and for a caller
-- who is coming.
local Text = require("games.linden.social.text")
local Wire = require("games.linden.records.wire")
local Cases = {}

local actions = {}

function actions.lines(inbox, detail)
    inbox.lines = {}
    for line in detail:gmatch("[^\n]+") do
        local number, count, name = unpack(Wire.split(line, "\t"))
        if name and Text.valid(name) then
            inbox.lines[#inbox.lines + 1] = {number = tonumber(number), count = tonumber(count), name = name}
        end
    end
end

function actions.list(inbox) inbox.cases = {} end

function actions.desk(inbox, on)
    local before = inbox.hotline
    inbox.hotline = on == "1"
    if before and not inbox.hotline then inbox:notify("Hotline", "Du bist abgemeldet.", "rescue")
    elseif inbox.hotline and not before then inbox:notify("Hotline", "Du bist angemeldet und nimmst Anrufe entgegen.", "rescue") end
end

function actions.open(inbox, detail)
    local id, number, x, z, age, name, text, helper =
        detail:match("^(%d+) (%d+) (%-?%d+) (%-?%d+) (%d+) ([^\n]+)\n([^\n]+)\n([^\n]*)$")
    if not id or not Text.valid(name) or not Text.valid(text) then return end
    local case = {id = tonumber(id), number = number, x = tonumber(x), z = tonumber(z), name = name, text = text,
                  at = clock.now() - tonumber(age), helper = helper ~= "" and helper or nil}
    for i, known in ipairs(inbox.cases) do
        if known.id == case.id then inbox.cases[i] = case return end
    end
    table.insert(inbox.cases, 1, case)
    if tonumber(age) == 0 and not case.helper then inbox:notify("Hotline · " .. name, text, "rescue") end
end

function actions.close(inbox, id)
    for i, case in ipairs(inbox.cases) do
        if case.id == tonumber(id) then table.remove(inbox.cases, i) return end
    end
end

function actions.sent(inbox, detail)
    local count, name = detail:match("^(%d+) (.+)$")
    if not count or not Text.valid(name) then return end
    inbox.alarm = nil
    inbox:notify(name, count == "0" and "Gerade sitzt niemand an der Hotline." or "Deine Nachricht ist angekommen.", "rescue")
end

function actions.help(inbox, detail)
    local job, name = detail:match("^([^\n]+)\n([^\n]+)$")
    if job and Text.valid(job) and Text.valid(name) then inbox:notify(job, name .. " ist unterwegs", "rescue") end
end

-- Somebody reached this operator over the hotline. The call itself rings like any other.
function actions.ring(inbox, name)
    if Text.valid(name) then inbox:notify("Hotline " .. name, "Anruf für dich", "call") end
end

function Cases.receive(inbox, data)
    local action, detail = data:match("^(%a+) ?\n?(.*)$")
    if actions[action] then actions[action](inbox, detail) end
end

return Cases
