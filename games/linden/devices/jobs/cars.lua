-- The car pool of a job: its models with their lowest rank on the left, the bays on the right.
local models = require("games.linden.vehicles.catalog")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Cars = {}
local garage = {}
for kind, spec in ipairs(models) do garage[kind] = {kind = kind, name = spec.name} end

local function sort(answer)
    if answer.lowest then return end
    answer.lowest, answer.bays = {}, {}
    for _, row in ipairs(answer.rows) do
        if row[1] == "car" then answer.lowest[tonumber(row[2])] = tonumber(row[3])
        else answer.bays[#answer.bays + 1] = {id = row[2], name = row[3]} end
    end
end

local function bays(ui, answer, a)
    Parts.title(ui, "Stellplätze", a.x, a.y + 8, a.w)
    ui:button("@bay", "Stellplatz hier einrichten", a.x, a.y + 24, a.w, 38)
    local note = "Der Wagen steht später genau dort und in der Richtung, in der du oder dein Wagen jetzt steht."
    local y = Parts.wrapped(ui, note, a.x, a.y + 72, a.w, 14) + 8
    for _, bay in ipairs(answer.bays) do
        if y + 40 > a.y + a.h then break end
        Widgets.row(ui, nil, a.x, y, a.w, 40)
        ui:text(bay.name, a.x + 6, y + 19, 16, ui.theme.ink, a.w - 114, nil, "bold")
        Widgets.quiet(ui, "@unbay " .. bay.id, "Entfernen", a.x + a.w - 100, y + 5, 98, 29)
        y = y + 40
    end
end

function Cars.draw(ui, a, c)
    local job, answer = Rows.job(c, c.page.job), Stack.fetch(c, "cars " .. c.page.job)
    if not job or not answer then return Rows.loading(ui, a) end
    sort(answer)
    local side = math.floor(a.w * 0.36)
    local body = Rows.head(ui, {x = a.x, y = a.y, w = a.w - side - 26, h = a.h}, job.name .. "  ·  Fuhrpark")
    Widgets.list(ui, c.hud, garage, body.y, a.y + a.h, 46, function(model, x, y, w)
        local kind = model.kind
        local lowest = answer.lowest[kind]
        Widgets.row(ui, nil, x, y, w, 46)
        ui:text(model.name, x + 8, y + 22, 17, lowest and ui.theme.ink or ui.theme.soft, w - 330, nil, lowest and "bold" or nil)
        if lowest then
            Widgets.quiet(ui, "@lowest " .. kind, Rows.lowest(job, lowest), x + w - 318, y + 7, 208, 31)
            Widgets.quiet(ui, "@cut " .. kind, "Entfernen", x + w - 104, y + 7, 100, 31)
        else Widgets.quiet(ui, "@add " .. kind, "Hinzufügen", x + w - 104, y + 7, 100, 31) end
    end, body.x, body.w)
    bays(ui, answer, {x = a.x + a.w - side, y = a.y, w = side, h = a.h})
end

function Cars.press(verb, value, c)
    local job, answer = Rows.job(c, c.page.job), Stack.fetch(c, "cars " .. c.page.job)
    if not job or not answer then return end
    sort(answer)
    if verb == "add" then c.hud:send(("jobs car %d %s 0"):format(job.id, value))
    elseif verb == "lowest" then
        c.hud:send(("jobs car %d %s %d"):format(job.id, value, Rows.raise(job, answer.lowest[tonumber(value)])))
    elseif verb == "cut" then c.hud:send(("jobs uncar %d %s"):format(job.id, value))
    elseif verb == "bay" then c.hud:send("jobs bay " .. job.id)
    elseif verb == "unbay" then c.hud:send(("jobs unbay %d %s"):format(job.id, value)) end
end

return Cars
