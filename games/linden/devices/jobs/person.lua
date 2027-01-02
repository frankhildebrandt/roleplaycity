-- One person and its rank in a job. Without a job of the page the server team picks one first.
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

-- The ranks of the person by the number of the job, as far as the server tells.
local function ranks(c)
    local answer = Stack.fetch(c, "person " .. c.page.person.id)
    if not answer or answer.ranks then return answer and answer.ranks end
    answer.ranks = {}
    for _, row in ipairs(answer.rows) do
        answer.ranks[tonumber(row[2])] = {id = tonumber(row[1]), title = row[4]}
    end
    return answer.ranks
end

-- All jobs of the server and what the person is there.
local function choose(ui, a, c, own)
    local answer = Stack.fetch(c, "list")
    if not answer then return Rows.loading(ui, a) end
    Parts.title(ui, "In welchem Job?", a.x, a.y + 8, a.w)
    Widgets.list(ui, c.hud, answer.rows, a.y + 24, a.y + a.h, 44, function(row, x, y, w)
        local rank = own[tonumber(row[1])]
        Widgets.row(ui, "@job " .. row[1], x, y, w, 44)
        ui:text(row[5], x + 10, y + 21, 17, ui.theme.ink, w * 0.5, nil, "bold")
        if rank then
            ui:text(rank.title, x + w - 12, y + 21, 15, ui.theme.accent, w * 0.44, "right", "bold")
        end
    end, a.x, a.w)
end

function Person.draw(ui, a, c)
    local page, person, own = c.page, c.page.person, ranks(c)
    local body = Rows.head(ui, a, person.name, person.id .. (person.account ~= "" and "  ·  Konto " .. person.account or ""))
    if not own then return Rows.loading(ui, body) end
    if not page.job then return choose(ui, body, c, own) end
    local job, rank = Rows.job(c, page.job), own[page.job] and own[page.job].id or 0
    if not job then return Rows.loading(ui, body) end
    if rank > 0 and free(c, job, rank) then
        Parts.confirm(ui, c, "dismiss", "Entlassen", a.x + a.w - 150, a.y + 4, 150, 38)
    end
    Parts.title(ui, job.name .. "  ·  Rang wählen", body.x, body.y + 8, body.w)
    Widgets.list(ui, c.hud, job.ranks, body.y + 24, a.y + a.h, 46, function(item, x, y, w)
        local now, open = item.id == rank, free(c, job, rank) and free(c, job, item.id)
        Widgets.row(ui, not now and open and "@set " .. item.id or nil, x, y, w, 46)
        ui:text(item.title, x + 10, y + 22, 17, (now or open) and ui.theme.ink or ui.theme.soft, w * 0.6, nil, "bold")
        ui:text(now and "Jetziger Rang" or Rows.pay(item.pay), x + w - 12, y + 22, 15, now and ui.theme.accent or ui.theme.soft,
            w * 0.34, "right", now and "bold" or nil)
    end, a.x, a.w)
end

-- Hiring, promoting and dismissing are the same message with another rank.
local function set(c, rank)
    local own = ranks(c)
    if not own then return end
    local before = own[c.page.job]
    c.hud:send(("jobs set %s %d %d"):format(c.page.person.id, before and before.id or 0, rank))
    Stack.back(c)
end

function Person.press(verb, value, c)
    if verb == "job" then c.page.job, c.hud.scroll = tonumber(value), 0
    elseif verb == "set" then set(c, tonumber(value))
    elseif verb == "dismiss" then set(c, 0) end
end

return Person
