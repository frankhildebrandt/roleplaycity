local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Items = require("games.linden.economy.ui.items")
local vehicles = require("games.linden.vehicles.catalog")
local Catalog = {
    tabs = {"Sitzung", "Inventar", "Geld", "Fahrzeuge", "Lua", "Figuren", "Wirtschaft", "Gegenstände"},
    presets = {"100", "1000", "10000"},
    goods = {}, cars = {},
}

local function article(good)
    return {id = good.id, title = good.name, detail = Items.describe(good), value = good.grams .. " g"}
end

-- A parcel without an order would vanish at once.
for _, good in ipairs(Goods) do
    if not good.sealed then Catalog.goods[#Catalog.goods+1] = article(good) end
end
Catalog.goods[#Catalog.goods+1] = {
    id = "locker", title = "Fachschlüssel", detail = "Schließfach am Motel",
    value = Luggage.locker.columns * Luggage.locker.rows .. " Felder",
}
for i, spec in ipairs(vehicles) do
    Catalog.cars[i] = {
        id = i, title = spec.name, detail = spec.category,
        value = ("%.2f m"):format(2 * spec.halfLength):gsub("%.", ","),
    }
end

-- The articles of the project leadership come before the fixed list, the latest first. Every change of them brings a new
-- table, and the menu asks twice per picture.
local known, inventory
function Catalog.inventory(inbox)
    local created = inbox.created
    if not created then return Catalog.goods end
    if created == known then return inventory end
    known, inventory = created, {}
    for _, item in ipairs(created) do
        if not item.retired then inventory[#inventory+1] = article(item.good) end
    end
    for _, good in ipairs(Catalog.goods) do inventory[#inventory+1] = good end
    return inventory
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
