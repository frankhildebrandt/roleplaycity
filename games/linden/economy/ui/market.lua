local targets = require("games.linden.island.atlas").targets
local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Items = require("games.linden.economy.ui.items")
local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")
local Market = {}

local function offer(id)
    local good = Goods[id]
    if good then return good.name, Items.describe(good), good.price end
    local bag = Bags[id]
    local size = ("%d Plätze · %d kg"):format(bag.slots, bag.grams / 1000)
    return id == "pack" and bag.name or "Fachschlüssel", size, bag.price
end

function Market.guide(ui, id)
    local site = Places[id]
    ui.title = site.name
    ui.hint = "Inventar schließen · Tab für die Inselkarte"
    local target = targets[site.destination] or site
    local stop = id == "cafe" or target.id == "kai"
    ui:add(stop and "Orte · Lindenkai" or "Gebäude · " .. target.name, site.label)
    for _, article in ipairs(site.stock) do
        local name, description, price = offer(article)
        ui:add(name, description, Money.format(price))
    end
end

function Market.offer(ui, id)
    local name, description, price = offer(id)
    ui.title, ui.hint = name, description
    local needed = id == "locker" and "motel" or id == "pack" and "shop"
    if needed and ui.here ~= needed then return Market.guide(ui, needed) end
    local function pay(title, source)
        ui:add(title, description, Money.format(price), function() ui:send("buy " .. id .. " " .. source) end)
    end
    pay("Bar kaufen", "cash")
    if ui.here ~= "gaengeviertel" then pay("Mit Karte kaufen", "bank") end
end

function Market.locality(ui)
    local site = Places[ui.here]
    if not site then
        ui.title, ui.hint = "Anlaufstellen", "Zum Einkaufen direkt an die Kasse gehen."
        for _, place in ipairs(Places) do
            ui:add(place.name, place.label, "Info", function() ui:open("guide", place.id) end)
        end
        return
    end
    ui.title, ui.hint = site.name, site.label
    for _, id in ipairs(site.stock) do
        local name, description, price = offer(id)
        if id == "locker" and ui.state.locker then
            ui:add("Mein Schließfach", "Schlüssel am Bund", "Öffnen", function() ui:select(3) end)
        elseif id ~= "pack" or not ui.state.pack then
            ui:add(name, description, Money.format(price), function() ui:open("offer", id) end)
        end
    end
    if Places.bank(ui.here) then
        ui:add("Bankservice", "Einzahlen, abheben, überweisen", "Geld", function() ui:select(2) end)
    end
end

return Market
