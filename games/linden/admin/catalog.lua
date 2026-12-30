local Goods = require("games.linden.economy.goods")
local Bags = require("games.linden.economy.bags")
local Items = require("games.linden.economy.ui.items")
local vehicles = require("games.linden.vehicles.catalog")
local Catalog = {
    tabs = {"Sitzung", "Inventar", "Geld", "Fahrzeuge", "Lua"},
    presets = {"100", "1000", "10000"},
    goods = {}, cars = {},
}

for _, good in ipairs(Goods) do
    Catalog.goods[#Catalog.goods+1] = {
        id = good.id, title = good.name, detail = Items.describe(good), value = good.grams .. " g",
    }
end
for _, id in ipairs({"pack", "locker"}) do
    local bag = Bags[id]
    Catalog.goods[#Catalog.goods+1] = {
        id = id, title = id == "pack" and bag.name or "Fachschlüssel",
        detail = id == "pack" and "Zusätzlicher Stauraum" or "Schließfach am Motel",
        value = (bag.columns * 2) .. " Felder",
    }
end
for i, spec in ipairs(vehicles) do
    Catalog.cars[i] = {
        id = i, title = spec.name, detail = spec.category,
        value = ("%.2f m"):format(2 * spec.halfLength):gsub("%.", ","),
    }
end

local function toggle(title, detail, on, command)
    return {title = title, detail = detail, active = on, value = on and "An" or "Aus", command = command}
end

-- At the wheel, offer the settings of this car. On foot, offer all models.
function Catalog.garage(view)
    local me, fleet = view.me, view.world and view.world.vehicles
    local car = fleet and me and me.state.car and fleet.list[me.state.car]
    if not car or car.driver ~= me.id then return Catalog.cars end
    local held = not car.unleashed
    return {toggle("Drosselung bei 280 km/h", car.spec.name, held, held and "limiter 0" or "limiter 1")}
end

function Catalog.session(a)
    local fly, noclip = a.mode == "fly", a.mode == "noclip"
    return {
        toggle("Unsterblichkeit", "Bedarf und Atem pausieren, Stürze abfangen", a.immortal,
            a.immortal and "immortal 0" or "immortal 1"),
        toggle("Fliegen", "Hindernisse bleiben fest", fly, fly and "flight off" or "flight fly"),
        toggle("Noclip", "Frei durch Wände fliegen", noclip, noclip and "flight off" or "flight noclip"),
        toggle("Debuganzeige", "Weltdaten für Screenshots", a.debug, a.debug and "debug 0" or "debug 1"),
        {title = "Position & Kamera", detail = "Weltdaten in die Zwischenablage", value = "Kopieren", command = "copy"},
    }
end

return Catalog
