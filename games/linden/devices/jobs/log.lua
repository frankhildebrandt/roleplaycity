-- Every change to one job, or to all of them with the number 0.
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.jobs.rows")
local Stack = require("games.linden.devices.stack")
local Widgets = require("games.linden.devices.widgets")
local Log = {}

local function row(entry, all)
    return function(ui, x, y, w)
        Widgets.row(ui, nil, x, y, w, 56)
        local after = entry.after == "-" and "beendet" or entry.after
        local change = entry.before == "-" and after or entry.before .. " > " .. after
        ui:text(entry.subject .. ":  " .. change, x + 10, y + 18, 16, ui.theme.ink, w - 20, nil, "bold")
        local about = {"Von " .. entry.name .. (entry.account ~= "" and entry.account ~= "-" and " (" .. entry.account .. ")" or ""),
                       os.date("%d.%m.%Y, %H:%M", entry.at) .. " Uhr"}
        if all then table.insert(about, 1, entry.place) end
        ui:text(table.concat(about, "  ·  "), x + 10, y + 40, 14, ui.theme.soft, w - 20)
    end
end

function Log.draw(ui, a, c)
    local page = c.page
    local answer = Stack.fetch(c, ("log %d %d"):format(page.job, page.before or 999999999))
    if not answer then return Rows.loading(ui, a) end
    if #answer.rows == 0 then return Parts.empty(ui, a, "Noch nichts geändert", "Hier steht später jede Änderung mit Namen.") end
    local more = answer.head[2] == "1"
    local foot = (more or page.before) and 44 or 0
    Widgets.list(ui, c.hud, answer.rows, a.y, a.y + a.h - foot, 56, function(line, x, y, w)
        row(Rows.entry(line), page.job == 0)(ui, x, y, w)
    end, a.x, a.w)
    local y = a.y + a.h - 36
    if page.before then Widgets.quiet(ui, "@newest", "Neueste", a.x, y, 130, 32) end
    if more then Widgets.quiet(ui, "@older " .. answer.rows[#answer.rows][1], "Ältere", a.x + a.w - 130, y, 130, 32) end
end

function Log.press(verb, value, c)
    if verb == "older" then c.page.before, c.hud.scroll = tonumber(value), 0
    elseif verb == "newest" then c.page.before, c.hud.scroll = nil, 0 end
end

return Log
