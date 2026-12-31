-- One car: fuel, damage and the way to the drawing board on the left, its history on the right.
local Reach = require("games.linden.garage.reach")
local Power = require("games.linden.vehicles.power")
local Parts = require("games.linden.devices.files.parts")
local Rows = require("games.linden.devices.tuning.rows")
local Widgets = require("games.linden.devices.widgets")
local Car = {}

local function fuel(ui, car, x, y, w)
    if Power.spec(car).kind == "pedal" then return y end
    local amount = math.floor(100 * car.energy + 0.5)
    Parts.title(ui, ("%s  ·  %d %%"):format(Power.spec(car).kind == "electric" and "Akku" or "Tank", amount), x, y + 8, w)
    overlay.rect(x, y + 24, w, 10, 5, ui.theme.quiet)
    overlay.rect(x, y + 24, math.max(10, w * amount / 100), 10, 5, amount > 15 and ui.theme.accent or ui.theme.danger)
    local list = {}
    for i, value in ipairs({0, 25, 50, 75, 100}) do list[i] = {id = "fuel " .. value, label = value .. " %", on = value == amount} end
    y = Parts.chips(ui, list, x, y + 46, w)
    return Parts.chips(ui, {{id = "fuel " .. math.max(0, amount - 5), label = "- 5 %"},
                            {id = "fuel " .. math.min(100, amount + 5), label = "+ 5 %"}}, x, y, w) + 14
end

local function damage(ui, car, x, y, w)
    local whole = car.damage == 0 and (car.dents or 0) == 0 and (car.doors or 0) == 0
    local text = whole and "Kein Schaden" or ("Schaden  ·  %d %%"):format(100 * car.damage + 0.5)
    Parts.title(ui, text, x, y + 8, w)
    if whole then return y + 32 end
    Widgets.quiet(ui, "@repair", "Reparieren", x, y + 24, w, 38)
    return y + 80
end

function Car.draw(ui, a, c, fetch)
    local car = c.car
    if not car or not Reach.near(c.view.world, c.view.me, car) then
        return Parts.empty(ui, a, "Zu weit weg", "Stell dich wieder neben den Wagen.")
    end
    local w = 300
    ui:text(Rows.plate(car.id) .. "  ·  " .. car.spec.name, a.x, a.y + 14, 22, ui.theme.ink, a.w, nil, "bold")
    ui:text(Rows.driver(car, c.view), a.x, a.y + 40, 16, ui.theme.soft, w)
    local y = a.y + 66
    if Reach.still(car) then
        y = damage(ui, car, a.x, fuel(ui, car, a.x, y, w), w)
        ui:button("@build", "Umbau und Abstimmung", a.x, y, w, 46, 0x212134, 0x52ead2)
    else
        ui:text("Der Wagen muss stehen.", a.x, y + 10, 17, ui.theme.warn, w, nil, "bold")
    end
    local list = {x = a.x + w + 28, y = a.y + 62, w = a.w - w - 28, h = a.h - 62}
    Parts.title(ui, "Verlauf", list.x, a.y + 44, list.w)
    local log = fetch(c, ("car %d %d"):format(car.id, Rows.before(c)))
    if not log then return Parts.empty(ui, list, "Einen Moment", "Der Verlauf wird geladen.") end
    if #log.rows == 0 then return Parts.empty(ui, list, "Noch im Werkszustand", "Jede Änderung an diesem Wagen steht später hier.") end
    Rows.log(ui, list, c, log)
end

return Car
