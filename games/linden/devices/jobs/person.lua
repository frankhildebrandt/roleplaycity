-- One person and its rank. Without a job of the page the server team picks one first.
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Person = {confirm = {dismiss = true}}

-- A leader decides about the ranks below the own one.
local function free(c, job, id)
    if c.jobs.role == "admin" then return true end
    local own = job.byID[c.job.rank]
    return id == 0 or job.byID[id] ~= nil and own ~= nil and job.byID[id].place < own.place
end

local function choose(ui, a, c)
    local answer = Stack.fetch(c, "list")
    if not answer then return Rows.loading(ui, a) end
    Parts.title(ui, "In welchem Job?", a.x, a.y + 8, a.w)
    Widgets.list(ui, c.hud, answer.rows, a.y + 24, a.y + a.h, 44, function(row, x, y, w)
        Widgets.row(ui, "@job " .. row[1], x, y, w, 44)
        ui:text(row[5], x + 10, y + 21, 17, ui.theme.ink, w - 20, nil, "bold")
    end, a.x, a.w)
end

function Person.draw(ui, a, c)
    local page, person = c.page, c.page.person
    local body = Rows.head(ui, a, person.name, person.id .. (person.account ~= "" and "  ·  Konto " .. person.account or ""))
    if person.rank < 0 then
        return Parts.empty(ui, body, "Hat schon einen Job", "Eine Figur arbeitet nur in einem Job. Sie muss dort erst aufhören.")
    end
    if person.rank > 0 and free(c, Rows.job(c, page.job or 0) or {byID = {}}, person.rank) then
        Parts.confirm(ui, c, "dismiss", "Entlassen", a.x + a.w - 150, a.y + 4, 150, 38)
    end
    if not page.job then return choose(ui, body, c) end
    local job = Rows.job(c, page.job)
    if not job then return Rows.loading(ui, body) end
    Parts.title(ui, job.name .. "  ·  Rang wählen", body.x, body.y + 8, body.w)
    Widgets.list(ui, c.hud, job.ranks, body.y + 24, a.y + a.h, 46, function(rank, x, y, w)
        local own, open = rank.id == person.rank, free(c, job, person.rank) and free(c, job, rank.id)
        Widgets.row(ui, not own and open and "@set " .. rank.id or nil, x, y, w, 46)
        ui:text(rank.title, x + 10, y + 22, 17, (own or open) and ui.theme.ink or ui.theme.soft, w * 0.6, nil, "bold")
        ui:text(own and "Jetziger Rang" or Rows.pay(rank.pay), x + w - 12, y + 22, 15, own and ui.theme.accent or ui.theme.soft,
            w * 0.34, "right", own and "bold" or nil)
    end, a.x, a.w)
end

-- Hiring, promoting and dismissing are the same message with another rank.
local function set(c, rank)
    c.hud:send(("jobs set %s %d %d"):format(c.page.person.id, c.page.person.rank, rank))
    Stack.back(c)
end

function Person.press(verb, value, c)
    if verb == "job" then c.page.job, c.hud.scroll = tonumber(value), 0
    elseif verb == "set" then set(c, tonumber(value))
    elseif verb == "dismiss" then set(c, 0) end
end

return Person
