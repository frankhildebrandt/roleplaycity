-- The pages of Berth that have a parked car brought to another car park: choose the place, then check and pay.
local Garages = require("games.linden.ownership.garages")
local Lots = require("games.linden.berth.lots")
local Money = require("games.linden.economy.money")
local Transfer = require("games.linden.berth.transfer")
local Widgets = require("games.linden.devices.widgets")
local Haul = {}

-- The car parks that a filter lets through, the nearest one to somebody first.
function Haul.lots(me, wanted)
    local list = {}
    for _, lot in ipairs(Lots) do if wanted(lot) then list[#list + 1] = lot end end
    table.sort(list, function(a, b) return (a.x - me.x)^2 + (a.z - me.z)^2 < (b.x - me.x)^2 + (b.z - me.z)^2 end)
    return list
end

function Haul.choose(ui, view, hud, entry)
    ui:text("Wohin soll " .. entry.plate .. "?", ui.w / 2, 106, 17, ui.theme.soft, ui.w - 30, "center")
    local from = Garages[entry.garage]
    local list = Haul.lots(view.me, function(lot) return lot ~= from end)
    Widgets.list(ui, hud, list, 124, ui.h - 40, 58, function(lot, x, y, w)
        local fee, minutes = Transfer.quote(from, lot)
        Widgets.row(ui, "@bring " .. lot.id, x, y, w, 58)
        ui:text(lot.name, x + 8, y + 20, 18, ui.theme.ink, w - 120, nil, "bold")
        ui:text(lot.place, x + 8, y + 41, 15, ui.theme.soft, w - 120)
        ui:text(Money.format(fee), x + w - 8, y + 20, 17, ui.theme.ink, 104, "right", "bold")
        ui:text(minutes .. " min", x + w - 8, y + 41, 15, ui.theme.soft, 104, "right")
    end)
end

function Haul.review(ui, order)
    local x, w = Widgets.column(ui, 420)
    ui:text(order.entry.plate .. "  ·  " .. order.entry.spec.name, ui.w / 2, 122, 18, ui.theme.ink, w, "center", "bold")
    for i, line in ipairs(order:lines()) do
        local y = 112 + i * 42
        Widgets.row(ui, nil, x, y, w, 42)
        ui:text(line[1], x + 8, y + 21, 16, ui.theme.soft, w * 0.4)
        ui:text(line[2], x + w - 8, y + 21, 17, ui.theme.ink, w * 0.56, "right", "bold")
    end
    if order.note then ui:text(order.note, ui.w / 2, 386, 15, ui.theme.warn, w, "center") end
    ui:button("@pay", order.waiting and "Einen Moment ..." or "Jetzt überführen", x, 404, w, 44)
end

return Haul
