local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Money = require("games.linden.economy.money")
local Items = {}

function Items.describe(good)
    if good.seconds then
        local speed = ("%.2f"):format(good.speed):gsub("%.", ",")
        return ("%s · %d s · bis %s m/s"):format(good.kind, good.seconds, speed)
    end
    local text = {}
    if good.food then text[#text+1] = "Hunger -" .. good.food .. " %" end
    if good.drink then text[#text+1] = "Durst -" .. good.drink .. " %" end
    return table.concat(text, " · ")
end

local function capacity(kind, bag)
    local grams, slots = Bags.load(bag)
    local limit = Bags[kind]
    return ("%d/%d Plätze · %d/%d g"):format(slots, limit.slots, grams, limit.grams)
end

local function container(ui, kind)
    local bag = ui.state[kind]
    ui:add(Bags[kind].name, capacity(kind, bag), "Öffnen", function() ui:open("bag", kind) end)
end

function Items.bags(ui)
    ui.title = "Taschen"
    container(ui, "pocket")
    if ui.state.pack then
        container(ui, "pack")
    else
        local info = ("%d Plätze · %d kg · Korn & Koje"):format(Bags.pack.slots, Bags.pack.grams / 1000)
        ui:add(Bags.pack.name, info, Money.format(Bags.pack.price), function()
            ui:open("offer", "pack")
        end)
    end
    ui.hint = "Öffne eine Tasche zum Benutzen oder Umpacken."
end

function Items.keys(ui)
    ui.title = "Schlüsselbund"
    if not ui.state.locker then
        ui:add("Fachschlüssel", "Motel Strandläufer · Rezeption", Money.format(Bags.locker.price), function()
            ui:open("offer", "locker")
        end)
        ui.hint = "Am Motel bekommst du dein eigenes Schließfach."
    elseif ui.here == "motel" then
        ui:add("Fachschlüssel", capacity("locker", ui.state.locker), "Aufschließen", function()
            ui:open("bag", "locker")
        end)
        container(ui, "pocket")
        if ui.state.pack then container(ui, "pack") end
        ui.hint = "Zum Einlagern einen Gegenstand in der Tasche wählen."
    else
        ui:add("Fachschlüssel", "Motel Strandläufer · Rezeption", "Am Bund", function()
            ui:open("guide", "motel")
        end)
        ui.hint = "Das Schließfach lässt sich nur vor Ort öffnen."
    end
end

function Items.bag(ui, kind)
    local bag = ui.state[kind]
    ui.title, ui.hint = Bags[kind].name, capacity(kind, bag)
    for _, good in ipairs(Goods) do
        if bag[good.id] then
            local count = bag[good.id]
            local amount = good.kind and count .. " Stück" or count .. " x  " .. good.grams .. " g"
            ui:add(good.name, Items.describe(good), amount, function()
                ui:open("item", good.id)
            end)
        end
    end
    if not next(bag) then ui:add("Leer", "Einkaufen kannst du unter Vor Ort.") end
end

function Items.item(ui, id)
    local kind, good = ui.page.parent.value, Goods[id]
    ui.title, ui.hint = good.name, Items.describe(good)
    if kind ~= "locker" then
        local action = good.food and "Essen" or good.drink and "Trinken" or "Konsumieren"
        ui:add(action, Items.describe(good), "1 Stück", function()
            if good.seconds and ui.state.remaining > ui.elapsed then return ui:open("risk", id) end
            ui:send("use " .. kind .. " " .. id)
        end)
    end
    for _, target in ipairs({"pocket", "pack", "locker"}) do
        if target ~= kind and ui.state[target] and (target ~= "locker" or ui.here == "motel") then
            local verb = target == "locker" and "Einlagern" or kind == "locker" and "Entnehmen" or "Umpacken"
            ui:add(verb .. " · " .. Bags[target].name, capacity(target, ui.state[target]), "1 Stück", function()
                ui:send("move " .. kind .. " " .. target .. " " .. id)
            end)
        end
    end
end

function Items.risk(ui, id)
    local kind = ui.page.parent.parent.value
    ui.title, ui.hint = "Aktiver Rausch", "Weiterer Konsum führt zur Bewusstlosigkeit."
    ui:add("Abbrechen", "Gegenstand behalten", nil, function() ui:back() end)
    ui:add("Trotzdem konsumieren", Goods[id].name, nil, function() ui:send("risk " .. kind .. " " .. id) end)
end

return Items
