local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Space = require("games.linden.economy.space")
local Items = {}

function Items.describe(good)
    if good.seconds then
        local speed = ("%.2f"):format(good.speed):gsub("%.", ",")
        return ("%s · %d s · bis %s m/s"):format(good.kind, good.seconds, speed)
    end
    if good.kind then return good.kind end
    if good.care then return ("Heilt %d s lang %d-mal so schnell"):format(good.care.seconds, good.care.times) end
    local text = {}
    if good.food then text[#text+1] = "Hunger -" .. good.food .. " %" end
    if good.drink then text[#text+1] = "Durst -" .. good.drink .. " %" end
    return table.concat(text, " · ")
end

function Items.capacity(kind, bag)
    local grams = Bags.load(bag)
    local limit = Bags[kind]
    return ("%d/%d Felder · %d/%d g"):format(Space.area(bag), 2*limit.columns, grams, limit.grams)
end

function Items.keys(ui)
    ui.title = "Schlüsselbund"
    if not ui.state.locker then
        ui:add("Keine Schlüssel", "Dein Schlüsselbund ist leer.")
    elseif ui.here == "motel" then
        ui:add("Fachschlüssel", Items.capacity("locker", ui.state.locker), "Aufschließen", function()
            ui:select(1)
        end, "locker")
        ui.hint = "Ziehe Stapel zwischen deinen Taschen und dem Schließfach."
    else
        ui:add("Fachschlüssel", "Motel Strandläufer · Rezeption", "Am Bund", function()
            ui:open("guide", "motel")
        end, "locker")
        ui.hint = "Das Schließfach lässt sich nur vor Ort öffnen."
    end
end

function Items.use(ui, kind, id, slot)
    local action = kind .. " " .. id .. (slot and " " .. slot or "")
    if Goods[id].seconds and ui.state.remaining > ui.elapsed then
        return ui:open("risk", {action = action, id = id})
    end
    ui:send("use " .. action)
end

function Items.risk(ui, item)
    local medicine = Goods[item.id].care ~= nil
    ui.title = medicine and "Noch eine Dosis?" or "Aktiver Rausch"
    ui.hint = medicine and "Zu viel davon führt zur Bewusstlosigkeit." or "Weiterer Konsum führt zur Bewusstlosigkeit."
    ui:add("Abbrechen", "Gegenstand behalten", nil, function() ui:back() end)
    ui:add(medicine and "Trotzdem anwenden" or "Trotzdem konsumieren", Goods[item.id].name, nil, function()
        ui:send("risk " .. item.action)
    end, item.id)
end

return Items
