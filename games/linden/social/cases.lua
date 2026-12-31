-- Emergency calls as a phone sees them: the crew on duty reads all open cases, a caller learns who is coming.
local Text = require("games.linden.social.text")
local Cases = {departments = {"Polizei", "Klinik"}}

local actions = {}

function actions.crew(inbox, detail)
    local police, clinic = detail:match("^(%d+) (%d+)$")
    if police then inbox.crew = {tonumber(police), tonumber(clinic)} end
end

function actions.list(inbox) inbox.cases = {} end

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
    if tonumber(age) == 0 and not case.helper then inbox:notify("Notruf · " .. name, text, "rescue") end
end

function actions.close(inbox, id)
    for i, case in ipairs(inbox.cases) do
        if case.id == tonumber(id) then table.remove(inbox.cases, i) return end
    end
end

function actions.sent(inbox, detail)
    local department, count = detail:match("^([12]) (%d+)$")
    if not department then return end
    inbox.alarm = nil
    local note = count == "0" and "Gerade ist niemand im Dienst." or "Dein Notruf ist angekommen."
    inbox:notify(Cases.departments[tonumber(department)], note, "rescue")
end

function actions.help(inbox, detail)
    local department, name = detail:match("^([12]) (.+)$")
    if department and Text.valid(name) then
        inbox:notify(Cases.departments[tonumber(department)], name .. " ist unterwegs", "rescue")
    end
end

function Cases.receive(inbox, data)
    local action, detail = data:match("^(%a+) ?(.*)$")
    if actions[action] then actions[action](inbox, detail) end
end

return Cases
