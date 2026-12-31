-- What everybody needs at the start of a shift: the notices, the colleagues and the own status.
local Files = require("games.linden.records.inbox")
local Units = require("games.linden.records.units")
local Kinds = require("games.linden.records.kinds")
local Text = require("games.linden.social.text")
local Draft = require("games.linden.devices.files.draft")
local Parts = require("games.linden.devices.files.parts")
local Rescue = require("games.linden.devices.rescue")
local Widgets = require("games.linden.devices.widgets")
local Overview = {}
local lights = {0x3f9a6a, 0xd08a2e, 0xb0433a, 0x8a8f9c}

function Overview.request() return "list notice " end
function Overview.place() return "list notice" end

local function status(ui, c, x, y, w)
    local mine = c.unit
    Parts.title(ui, mine and "Du bist " .. Files.sign(mine, c.department) or "Dein Status", x, y + 8, w)
    local width = (w - 8) / 2
    for i, name in ipairs(Units.states) do
        local left, top, active = x + (i - 1) % 2 * (width + 8), y + 22 + math.floor((i - 1) / 2) * 40, mine and mine.state == i
        ui:button("@status " .. i, name, left, top, width, 33, active and lights[i] or ui.theme.quiet, not active and ui.theme.ink or nil)
    end
    return y + 110
end

local function crew(ui, c, x, y, w, bottom)
    local units = c.files.units or {}
    Parts.title(ui, #units .. " im Dienst", x, y + 8, w)
    y = y + 22
    for _, unit in ipairs(units) do
        if y + 44 > bottom then break end
        Widgets.row(ui, "@person " .. unit.number, x, y, w, 44)
        overlay.circle(x + 14, y + 21, 5, lights[unit.state])
        ui:text(unit.name, x + 28, y + 14, 16, ui.theme.ink, w - 36, nil, "bold")
        ui:text(Files.sign(unit, c.department) .. "  ·  " .. unit.title, x + 28, y + 32, 13, ui.theme.soft, w - 36)
        y = y + 44
    end
end

local function calls(ui, c, x, y, w)
    local open = Rescue.badge(c.view.inbox)
    local text = not c.view.inbox.hotline and "Hotline: nicht angemeldet" or open == 0 and "Keine offenen Nachrichten"
        or open == 1 and "Eine offene Nachricht" or open .. " offene Nachrichten"
    ui:button("@calls", text, x, y, w, 40, open > 0 and ui.theme.danger or ui.theme.quiet, open == 0 and ui.theme.ink or nil)
end

local function notice(ui, record, x, y, w)
    local lines = Text.wrap(record.text, ui.fonts.body, 16, w - 28)
    local h = 58 + #lines * 21
    local hot = ui:area("@read " .. record.id, x, y, w, h)
    overlay.rect(x, y, w, h, 14, hot and ui.theme.hover or ui.theme.panel)
    ui:text(record.title, x + 14, y + 18, 18, ui.theme.ink, w - 28, nil, "bold")
    for i, line in ipairs(lines) do ui:text(line, x + 14, y + 38 + (i - 1) * 21, 16, ui.theme.ink, w - 26) end
    ui:text(record.author .. "  ·  " .. Widgets.age(record.changed), x + 14, y + h - 14, 14, ui.theme.soft, w - 28)
    return y + h + 8
end

function Overview.draw(ui, a, c)
    local side = 224
    local w, x = a.w - side - 20, a.x + a.w - side
    crew(ui, c, x, status(ui, c, x, a.y, side) + 6, side, a.y + a.h)
    calls(ui, c, a.x, a.y, w)
    Parts.title(ui, "Aushang", a.x, a.y + 66, w)
    if c:may("notice") then Widgets.quiet(ui, "@new", "Neuer Aushang", a.x + w - 136, a.y + 50, 136, 30) end
    local list = {x = a.x, y = a.y + 88, w = w, h = a.h - 88}
    if not c.data then return Parts.loading(ui, list) end
    if #c.data.rows == 0 then return Parts.empty(ui, list, "Nichts ausgehängt", "Hier steht, was die ganze Schicht wissen soll.") end
    Parts.scroll(ui, list, c, function(y)
        for _, record in ipairs(c.data.rows) do y = notice(ui, record, list.x, y, w) end
        return y
    end)
end

function Overview.press(verb, value, c)
    if verb == "status" then c:send("status " .. value)
    elseif verb == "calls" then c:go({name = "calls"})
    elseif verb == "new" then c:write(Draft.new(Kinds.choices("notice", c.department)[1])) end
end

return Overview
