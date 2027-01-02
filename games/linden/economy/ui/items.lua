local Bags = require("games.linden.economy.bags")
local Goods = require("games.linden.economy.goods")
local Luggage = require("games.linden.economy.luggage")
local Space = require("games.linden.economy.space")
local Text = require("games.linden.social.text")
local Items = {}

local function kilos(grams)
    return (("%.1f"):format(grams / 1000):gsub("%.0$", ""):gsub("%.", ","))
end

function Items.describe(good)
    if good.created then return good.text == "" and "Ohne Beschreibung" or good.text or "Keine Angaben vorhanden" end
    if good.sealed then return "Zugeklebt" end
    if good.rank then return ("%d Felder · trägt %s kg"):format(good.columns * good.rows, kilos(good.load)) end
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

-- What the details say about a thing. A parcel names its recipient.
function Items.detail(ui, r)
    local errands = ui.inbox and ui.inbox.errands
    local goal = r.key and errands and errands.known[r.key]
    return goal and "Für " .. goal.name or Items.describe(Goods[r.id])
end

-- The description of an article of the project leadership can be long and takes up to so many lines. All other texts fit
-- into one.
function Items.lines(good, text, font, size, width, most)
    if not good.created then return {text} end
    local lines = Text.wrap(text, font, size, width)
    if #lines > most then lines = {unpack(lines, 1, most - 1)} lines[most] = text:sub(#table.concat(lines) + 1) end
    return lines
end

function Items.capacity(bag)
    return ("%d / %d Felder · %s / %s kg"):format(Space.used(bag), Space.count(bag), kilos(Bags.load(bag)),
        kilos(Luggage[bag.id].load))
end

-- Size and weight of a thing with everything inside.
function Items.measure(r)
    local good = Goods[r.id]
    local grams = r.thing and Bags.weight(r.thing) or r.count * good.grams
    local text = ("%d × %d · %s"):format(good.w, good.h, grams < 1000 and grams .. " g" or kilos(grams) .. " kg")
    return r.count > 1 and r.count .. " Stück · " .. text or text
end

function Items.keys(ui)
    ui.title = "Schlüsselbund"
    if not ui.state.locker then
        ui:add("Keine Schlüssel", "Dein Schlüsselbund ist leer.")
    elseif ui.here == "motel" then
        ui:add("Fachschlüssel", Items.capacity(ui.state.locker), "Aufschließen", function()
            ui:select(1)
            ui.container = "locker"
        end, "locker")
        ui.hint = "Ziehe Gegenstände und ganze Taschen zwischen dir und dem Schließfach."
    else
        ui:add("Fachschlüssel", "Motel Strandläufer · Rezeption", "Am Bund", function()
            ui:open("guide", "motel")
        end, "locker")
        ui.hint = "Das Schließfach lässt sich nur vor Ort öffnen."
    end
end

function Items.use(ui, kind, slot, id)
    local action = kind .. " " .. slot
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
