-- The doors the server team gave to a job. Those of the own building belong to it without an entry.
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Doors = {}

function Doors.draw(ui, a, c)
    local job, answer = Rows.job(c, c.page.job), Stack.fetch(c, "doors " .. c.page.job)
    if not job or not answer then return Rows.loading(ui, a) end
    local note = job.base > 0
        and "Die Türen im eigenen Gebäude gehören immer dazu. Hier stehen alle weiteren."
        or "Wer das Recht hat, schließt diese Türen mit F ab."
    local body = Rows.head(ui, a, job.name .. "  ·  Türen", note)
    ui:button("@add", "Tür vor mir zuordnen", a.x + a.w - 210, a.y, 210, 38)
    if #answer.rows == 0 then return Parts.empty(ui, body, "Keine weiteren Türen", "Stell dich an eine Tür und ordne sie zu.") end
    Widgets.list(ui, c.hud, answer.rows, body.y, a.y + a.h, 54, function(row, x, y, w)
        Widgets.row(ui, nil, x, y, w, 54)
        ui:text(row[3], x + 10, y + 18, 17, ui.theme.ink, w - 380, nil, "bold")
        local floor, east, south = row[1]:match("^(%S+) (%S+) (%S+)$")
        ui:text(("Etage %s  ·  %s / %s"):format(floor, east, south), x + 10, y + 39, 14, ui.theme.soft, w - 380)
        Widgets.quiet(ui, "@lowest " .. row[1], Rows.lowest(job, tonumber(row[2])), x + w - 356, y + 10, 236, 33)
        Widgets.quiet(ui, "@cut " .. row[1], "Entfernen", x + w - 112, y + 10, 108, 33)
    end, a.x, a.w)
end

function Doors.press(verb, value, c)
    local job, answer = Rows.job(c, c.page.job), Stack.fetch(c, "doors " .. c.page.job)
    if verb == "add" then return c.hud:send("jobs door " .. c.page.job) end
    if verb == "cut" then return c.hud:send(("jobs undoor %d %s"):format(c.page.job, value)) end
    for _, row in ipairs(verb == "lowest" and job and answer and answer.rows or {}) do
        if row[1] == value then
            return c.hud:send(("jobs lowest %d %d %s"):format(job.id, Rows.raise(job, tonumber(row[2])), value))
        end
    end
end

return Doors
