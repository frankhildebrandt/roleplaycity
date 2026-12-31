-- The cars within reach of the mechanic.
local Reach = require("games.linden.garage.reach")
local Parts = require("games.linden.devices.files.parts")
local Icons = require("games.linden.devices.icons")
local Rows = require("games.linden.devices.tuning.rows")
local Widgets = require("games.linden.devices.widgets")
local Near = {}

function Near.draw(ui, a, c)
    local cars = Reach.list(c.view.world, c.view.me)
    if #cars == 0 then return Parts.empty(ui, a, "Kein Wagen in der Nähe", "Stell dich neben das Fahrzeug, an dem du arbeiten willst.") end
    Widgets.list(ui, c.hud, cars, a.y, a.y + a.h, 66, function(car, x, y, w)
        Widgets.row(ui, "@car " .. car.id, x, y, w, 66)
        Icons.draw("tuning", x + 26, y + 32, 26, ui.theme.accent)
        ui:text(Rows.plate(car.id) .. "  ·  " .. car.spec.name, x + 54, y + 22, 18, ui.theme.ink, w - 70, nil, "bold")
        ui:text(Rows.condition(car, c.view), x + 54, y + 45, 15, ui.theme.soft, w - 70)
    end, a.x, a.w)
end

return Near
