-- One job for the server team: its ranks from the top to the bottom, and the ways to everything else that belongs to it.
local Rights = require("games.linden.jobs.rights")
local Icons = require("games.linden.devices.icons")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Job = {}
local sections = {company = "Betrieb", people = "Leute", doors = "Türen", cars = "Fuhrpark", log = "Protokoll", form = "Name und Dienststelle"}

local function summary(rank, job)
    local list = {}
    for _, right in ipairs(Rights) do if rank.rights[right.key] and Rights.shown(right, job) then list[#list + 1] = right.title end end
    return #list > 0 and table.concat(list, ", ") or "Keine Rechte"
end

local function arrow(ui, name, rank, x, y)
    Widgets.quiet(ui, "@" .. name .. " " .. rank.id, "", x, y, 36, 34)
    Icons.draw(name, x + 18, y + 17, 16, ui.theme.ink)
end

function Job.draw(ui, a, c)
    local job = Rows.job(c, c.page.job)
    if not job then return Rows.loading(ui, a) end
    local body = Rows.head(ui, a, job.name, Rows.stations[job.base])
    local chips = {}
    for _, name in ipairs({"company", "people", "doors", "cars", "log", "form"}) do chips[#chips + 1] = {id = "go " .. name, label = sections[name]} end
    local y = Parts.chips(ui, chips, body.x, body.y, body.w - 160)
    ui:button("@new", "Neuer Rang", a.x + a.w - 150, body.y - 4, 150, 38)
    Widgets.list(ui, c.hud, job.ranks, y + 10, a.y + a.h, 58, function(rank, left, top, w)
        Widgets.row(ui, "@rank " .. rank.id, left, top, w - 84, 58)
        ui:text(rank.title, left + 10, top + 19, 18, ui.theme.ink, w * 0.5, nil, "bold")
        ui:text(Rows.pay(rank.pay), left + w - 96, top + 19, 15, ui.theme.accent, w * 0.3, "right", "bold")
        ui:text(summary(rank, job), left + 10, top + 41, 14, ui.theme.soft, w - 110)
        if rank.place < #job.ranks then arrow(ui, "up", rank, left + w - 78, top + 11) end
        if rank.place > 1 then arrow(ui, "down", rank, left + w - 38, top + 11) end
    end, a.x, a.w)
end

function Job.press(verb, value, c)
    local job = Rows.job(c, c.page.job)
    if verb == "go" and sections[value] then Stack.go(c, {name = value, job = c.page.job})
    elseif verb == "rank" then Stack.go(c, {name = "rank", job = c.page.job, rank = tonumber(value)})
    elseif verb == "new" then Stack.go(c, {name = "rank", job = c.page.job, rank = 0})
    elseif job and (verb == "up" or verb == "down") then
        c.hud:send(("jobs move %d %d %s %d"):format(job.id, job.revision, value, verb == "up" and 1 or -1))
    end
end

return Job
