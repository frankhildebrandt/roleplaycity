local targets = require("games.linden.island.atlas").targets
local Luggage = require("games.linden.economy.luggage")
local Goods = require("games.linden.economy.goods")
local Items = require("games.linden.economy.ui.items")
local Money = require("games.linden.economy.money")
local Places = require("games.linden.economy.places")
local Market = {}

function Market.offer(id)
    local good = Goods[id]
    if good then return good.name, Items.describe(good), good.price end
    local locker = Luggage[id]
    return "Fachschlüssel", ("%d Felder · %d kg"):format(locker.columns * locker.rows, locker.load / 1000), locker.price
end

function Market.guide(ui, id)
    local site = Places[id]
    ui.title = site.name
    ui.hint = "Inventar schließen · M für die Inselkarte"
    local target = targets[site.destination] or site
    local stop = id == "cafe" or target.id == "kai"
    local category = site.bar and "Unterhaltung" or "Gebäude"
    ui:add(stop and "Orte · Lindenkai" or category .. " · " .. target.name, site.label)
    for _, article in ipairs(site.stock) do
        local name, description, price = Market.offer(article)
        ui:add(name, description, Money.format(price), nil, article)
    end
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
    if ui.here == "motel" and ui.state.locker then
        ui:add("Mein Schließfach", "Schlüssel am Bund", "Öffnen", function()
            ui:select(1)
            ui.container = "locker"
        end, "locker")
    elseif site.bank then
        ui:add("Bankservice", "Einzahlen, abheben, überweisen", "Geld", function() ui:select(2) end)
    end
end

return Market
