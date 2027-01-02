-- The pages of Berth for passing a car on to another player: the price, the open offer, and what the buyer sees of the
-- car before paying.
local Field = require("games.linden.devices.field")
local Garages = require("games.linden.ownership.garages")
local Money = require("games.linden.economy.money")
local Names = require("games.linden.vehicles.workshop.names")
local Power = require("games.linden.vehicles.power")
local Tabs = require("games.linden.vehicles.workshop.tabs")
local Tuning = require("games.linden.vehicles.tuning")
local Widgets = require("games.linden.devices.widgets")
local Deal = {}

local function price(cents)
    return cents == 0 and "Geschenk" or Money.format(cents)
end

function Deal.field()
    return Field.new(9, {only = "[%d,.]"})
end

-- An empty field is no present, only a typed zero is.
function Deal.cents(text)
    return text:match("^0[,.]?0*$") and 0 or Money.parse(text)
end

function Deal.price(ui, state, entry, time)
    local x, w = Widgets.column(ui, 420)
    ui:text("An " .. state.buyer.name, ui.w / 2, 118, 21, ui.theme.ink, w, "center", "bold")
    ui:text(entry.plate .. "  ·  " .. entry.spec.name, ui.w / 2, 146, 16, ui.theme.soft, w, "center")
    Field.draw(ui, state.price, x, 176, w, 1, "Preis in EUR, 0 zum Verschenken", time)
    local cents = Deal.cents(state.price.value)
    ui:text(cents and price(cents) or "Zum Beispiel 3200", ui.w / 2, 236, 16, ui.theme.soft, w, "center")
    if cents then ui:button("@offer", "Anbieten", x, 258, w, 44) end
    ui:text("Mit dem Wagen gehen alle Schlüssel weg.", ui.w / 2, 326, 15, ui.theme.soft, w, "center")
end

-- The own offer, until somebody decides.
function Deal.waiting(ui, sale, x, y, w)
    ui:text(("%s überlegt  ·  %s"):format(sale.name, price(sale.cents)), ui.w / 2, y + 14, 16, ui.theme.ink, w, "center", "bold")
    Widgets.quiet(ui, "@withdraw", "Angebot zurückziehen", x, y + 34, w, 42)
end

function Deal.banner(ui, bid, top)
    local x, w = Widgets.column(ui)
    ui:button("@bid", ("%s bietet dir %s an"):format(bid.name, bid.plate), x, top, w, 42)
    return top + 52
end

local function percent(value)
    return ("%d %%"):format(math.max(1, 100 * value + 0.5))
end

-- Every line about the car: where it is, how it is, and each part that differs from the factory.
local function facts(bid)
    local car = bid.state
    local list = {{"Steht", bid.garage and Garages[bid.garage].name or "Auf der Straße"}}
    if Power.spec(bid).kind ~= "pedal" then
        list[2] = {Power.spec(bid).kind == "electric" and "Akku" or "Tank", car.energy > 0 and percent(car.energy) or "Leer"}
    end
    list[#list + 1] = {"Schaden", car.damage > 0 and percent(car.damage) or car.dents > 0 and "Kleine Beulen" or "Keiner"}
    if bid.doors ~= 0 then list[#list + 1] = {"Türen", "Beschädigt"} end
    local stock, fit = Tuning.decode(bid.spec, Tuning.stock), Tuning.decode(bid.spec, bid.code)
    for _, key in ipairs(Tabs.fields) do
        if fit[key] ~= stock[key] then list[#list + 1] = {Names.field(key), Names.choice(key, fit[key])} end
    end
    return list
end

function Deal.review(ui, hud, order)
    local bid, x, w = order.bid, Widgets.column(ui, 420)
    bid.facts = bid.facts or facts(bid)
    ui:text(bid.plate .. "  ·  " .. bid.spec.name, ui.w / 2, 108, 19, ui.theme.ink, w, "center", "bold")
    ui:text("Von " .. bid.name, ui.w / 2, 132, 16, ui.theme.soft, w, "center")
    local bottom = ui.h - 196
    Widgets.list(ui, hud, bid.facts, 148, bottom, 34, function(line, left, y, width)
        Widgets.row(ui, nil, left, y, width, 34)
        ui:text(line[1], left + 8, y + 17, 15, ui.theme.soft, width * 0.42)
        ui:text(line[2], left + width - 8, y + 17, 16, ui.theme.ink, width * 0.54, "right", "bold")
    end, x, w)
    local lines = order:lines()
    ui:text(price(bid.cents), ui.w / 2, bottom + 20, 24, ui.theme.ink, w, "center", "bold")
    ui:text(order.note or "Konto danach   " .. lines[#lines][2], ui.w / 2, bottom + 46, 15,
        order.note and ui.theme.warn or ui.theme.soft, w, "center")
    local half = (w - 10) / 2
    Widgets.quiet(ui, "@decline", "Ablehnen", x, bottom + 66, half, 44)
    ui:button("@pay", order.waiting and "Moment ..." or bid.cents == 0 and "Annehmen" or "Kaufen", x + half + 10, bottom + 66, half, 44)
end

return Deal
