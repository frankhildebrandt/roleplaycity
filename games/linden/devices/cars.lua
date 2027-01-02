-- Berth lists the own and the borrowed cars with the place where they stand, and all car parks of the island. The owner
-- passes keys on and takes them back, or sells the car. Whoever has a key can have a parked car brought to another car park.
local Cars = require("games.linden.ownership.inbox")
local Deal = require("games.linden.devices.deal")
local Garages = require("games.linden.ownership.garages")
local Haul = require("games.linden.devices.haul")
local Money = require("games.linden.economy.money")
local Order = require("games.linden.ownership.order")
local Transfer = require("games.linden.berth.transfer")
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Widgets = require("games.linden.devices.widgets")
local nearby = require("games.linden.social.nearby")
local Berth = {title = "Berth", kind = "Parken und Schlüssel", icon = "berth", color = 0x1f4b57, ink = 0xf3c969}

local function sheet(hud)
    return hud:sheet("cars")
end

-- Somebody else's offer comes first, unless this is only the way back to the page before.
function Berth.open(view, hud)
    local state, bid = sheet(hud), view.inbox.cars.bid
    if bid and not state.leaving then
        local seen = state.order and state.order.bid == bid
        state.order, state.mode, state.plate = seen and state.order or Order.deal(hud, view.inbox, bid), nil, nil
    elseif state.order then state.order = nil elseif state.mode then state.mode = nil else state.plate = nil end
    state.asked, state.leaving = nil, nil
end

function Berth.back(hud)
    local state = sheet(hud)
    state.leaving = (state.plate or state.order) and true
    return state.leaving and "cars" or "home"
end

function Berth.badge(inbox)
    return inbox.cars.bid and 1 or 0
end

function Berth.field(hud)
    local state = sheet(hud)
    return state.mode == "price" and state.price
end

local function distance(from, to)
    local meters = math.sqrt((from.x - to.x)^2 + (from.z - to.z)^2)
    return meters < 1000 and ("%d m"):format(meters) or ("%.1f km"):format(meters / 1000):gsub("%.", ",")
end

local function place(entry, view)
    if not entry.car then
        local garage = Garages[entry.garage]
        if entry.impound then return "Abgeschleppt  ·  " .. garage.name end
        if entry.arrives then return ("Kommt nach %s  ·  %d min"):format(garage.name, Cars.minutes(entry)) end
        return garage.name .. "  ·  " .. garage.place
    end
    local car = Cars.located(entry, view.world.vehicles)
    if not car then return "Unterwegs" end
    if view.me.state.car == car.id then return "Du sitzt darin" end
    return "Unterwegs  ·  " .. distance(car, view.me) .. " entfernt"
end

-- Why the police had a car towed and what gets it back.
local function towed(impound)
    return ("Abgeschleppt  ·  %s  ·  %s"):format(impound.name, impound.locked and "gesperrt" or Money.format(impound.fee))
end

local function plate(ui, text, x, y, w, h)
    overlay.rect(x, y, w, h, h * 0.16, 0x14252a)
    overlay.rect(x + 1.5, y + 1.5, w - 3, h - 3, h * 0.13, 0xfff8de)
    overlay.rect(x + 1.5, y + 1.5, w * 0.1, h - 3, h * 0.13, 0x2f5f9e)
    ui:text(text, x + w * 0.55, y + h / 2, h * 0.62, 0x14252a, w * 0.84, "center", "bold")
end

-- The car parks of this island, the nearest one first.
local function lots(ui, view, hud, top)
    local me = view.me
    local list = Haul.lots(me, function(lot) return lot.place == Transfer.island(me) end)
    Widgets.list(ui, hud, list, top, ui.h - 40, 58, function(lot, x, y, w)
        Widgets.row(ui, "@lot " .. lot.id, x, y, w, 58)
        ui:text(lot.name, x + 8, y + 20, 18, ui.theme.ink, w - 90, nil, "bold")
        ui:text(#lot.bays .. " Buchten", x + 8, y + 41, 15, ui.theme.soft, w - 90)
        ui:text(distance(me, lot), x + w - 8, y + 28, 16, ui.theme.soft, 78, "right")
    end)
end

local function overview(ui, view, hud, state)
    local top = Widgets.tabs(ui, {"Wagen", "Parkplätze"}, state.tab or 1, 97)
    if view.inbox.cars.bid then top = Deal.banner(ui, view.inbox.cars.bid, top) end
    if state.tab == 2 then return lots(ui, view, hud, top) end
    local list = view.inbox.cars.list
    if #list == 0 then
        return Widgets.empty(ui, "Noch kein eigener Wagen", "Im Autohaus am Osttor und auf Klint gibt es welche.", 210)
    end
    Widgets.list(ui, hud, list, top, ui.h - 40, 66, function(entry, x, y, w)
        Widgets.row(ui, "@car " .. entry.plate, x, y, w, 66)
        plate(ui, entry.plate, x + 6, y + 19, 92, 27)
        ui:text(entry.spec.name .. (entry.mine and "" or "  ·  geliehen"), x + 110, y + 22, 18, ui.theme.ink, w - 116, nil, "bold")
        ui:text(place(entry, view), x + 110, y + 44, 15, ui.theme.soft, w - 116)
    end)
end

local function holders(ui, view, hud, entry, asked, top)
    if #entry.holders == 0 then
        local x, w = Widgets.column(ui, 420)
        return ui:text("Nur du hast einen Schlüssel.", x + w / 2, top + 18, 16, ui.theme.soft, w, "center")
    end
    Widgets.list(ui, hud, entry.holders, top, ui.h - 40, 52, function(number, x, y, w)
        local person = Phonebook.person(view.inbox, number)
        Widgets.row(ui, nil, x, y, w, 52)
        People.face(ui, person, x + 24, y + 25, 17)
        ui:text(person.name, x + 50, y + 25, 17, ui.theme.ink, w - 170, nil, "bold")
        ui:button("@recall " .. number, asked == number and "Sicher?" or "Zurückholen", x + w - 110, y + 9, 106, 34,
            ui.theme.quiet, ui.theme.ink)
    end)
end

-- Why the last request on this page failed.
local function answer(view, state)
    local reply = view.inbox.cars.reply
    return state.sent and reply ~= state.last and reply.reason
end

local function detail(ui, view, hud, entry, state)
    local x, w = Widgets.column(ui, 420)
    plate(ui, entry.plate, ui.w / 2 - 92, 104, 184, 52)
    ui:text(entry.spec.name, ui.w / 2, 180, 22, ui.theme.ink, w, "center", "bold")
    ui:text(entry.impound and towed(entry.impound) or place(entry, view), ui.w / 2, 205, 16, ui.theme.soft, w, "center")
    local parked = not entry.car and not entry.arrives and not entry.impound
    local half = (w - 10) / 2
    local map = parked and "Karte" or entry.impound and "Weg zu " .. Garages[entry.garage].name or "Auf der Karte zeigen"
    ui:button("@map", map, x, 226, parked and half or w, 42)
    if parked then ui:button("@haul", "Überführen", x + half + 10, 226, half, 42) end
    if not entry.mine then
        return ui:text("Dir wurde ein Schlüssel geliehen.", ui.w / 2, 292, 16, ui.theme.soft, w, "center")
    end
    local sale = view.inbox.cars.sale
    if sale and sale.plate == entry.plate then return Deal.waiting(ui, sale, x, 276, w) end
    Widgets.quiet(ui, "@lend", "Schlüssel geben", x, 276, half, 42)
    Widgets.quiet(ui, "@sell", "Verkaufen", x + half + 10, 276, half, 42)
    local failed = answer(view, state)
    if failed then ui:text(failed, ui.w / 2, 334, 15, ui.theme.warn, w, "center") end
    holders(ui, view, hud, entry, state.asked, 346)
end

-- The contacts within reach. A second key for the same person makes no sense, a sale does.
local function recipients(view, entry, selling)
    local list, known = {}, {}
    for _, number in ipairs(selling and {} or entry.holders) do known[number] = true end
    for _, person in ipairs(Phonebook.sorted(view.inbox)) do
        local peer = person.slot and not person.stranger and not known[person.number] and view.players[person.slot]
        if peer and nearby(view.world, view.me, peer) then list[#list + 1] = person end
    end
    return list
end

local function choose(ui, view, hud, entry, selling)
    local question = selling and "Wer soll %s bekommen?" or "Wer darf %s fahren?"
    ui:text(question:format(entry.plate), ui.w / 2, 106, 17, ui.theme.soft, ui.w - 30, "center")
    local list = recipients(view, entry, selling)
    if #list == 0 then return Widgets.empty(ui, "Kein Kontakt in der Nähe", "Ihr müsst nah beieinander stehen.", 170) end
    Widgets.list(ui, hud, list, 124, ui.h - 40, 58, function(person, x, y, w)
        Widgets.row(ui, "@to " .. person.number, x, y, w, 58)
        People.face(ui, person, x + 24, y + 28, 19)
        ui:text(person.name, x + 53, y + 28, 18, ui.theme.ink, w - 60, nil, "bold")
    end)
end

function Berth.draw(ui, view, hud, time)
    local state = sheet(hud)
    if state.order and state.order.bid then
        state.order:sync()
        if state.order.bid == view.inbox.cars.bid then return Deal.review(ui, hud, state.order) end
        state.order = nil
    end
    local entry = view.inbox.cars:find(state.plate)
    if not entry then
        state.plate, state.mode = nil, nil
        return overview(ui, view, hud, state)
    end
    if state.order then
        state.order:sync()
        if not state.order.done then return Haul.review(ui, state.order) end
        state.order, state.mode = nil, nil
    end
    if state.mode == "haul" then return Haul.choose(ui, view, hud, entry) end
    if state.mode == "price" then return Deal.price(ui, state, entry, time) end
    if state.mode then return choose(ui, view, hud, entry, state.mode == "sell") end
    detail(ui, view, hud, entry, state)
end

local function request(view, hud, verb, number)
    local state = sheet(hud)
    state.sent, state.last = true, view.inbox.cars.reply
    hud:send(("cars %s %s %s"):format(verb, number, state.plate))
end

local function offer(view, hud, state)
    local cents = Deal.cents(state.price.value)
    if not cents then return end
    state.mode, state.sent, state.last = nil, true, view.inbox.cars.reply
    hud:send(("deal offer %s %d %s"):format(state.buyer.number, cents, state.plate))
end

local function locate(view, hud, spot, name)
    hud:show("map", view, nil, {x = spot.x, z = spot.z, name = name})
end

function Berth.press(action, view, hud)
    local state = sheet(hud)
    local verb, rest = action:match("^(%l+) ?(.*)$")
    if verb == "car" then
        state.plate, state.sent, hud.scroll = rest, nil, 0
        return
    end
    if verb == "tab" then state.tab, hud.scroll = tonumber(rest), 0 return end
    if verb == "lot" then return locate(view, hud, Garages[rest], Garages[rest].name) end
    local bid = view.inbox.cars.bid
    if verb == "bid" and bid then state.order, hud.scroll = Order.deal(hud, view.inbox, bid), 0 return end
    if verb == "pay" and state.order then return state.order:pay() end
    if verb == "decline" then return hud:send("deal decline") end
    local entry = view.inbox.cars:find(state.plate)
    if not entry then return end
    if verb == "map" then
        return locate(view, hud, Cars.located(entry, view.world.vehicles) or Garages[entry.garage], entry.plate)
    end
    if verb == "lend" or verb == "haul" or verb == "sell" then state.mode, hud.scroll = verb, 0
    elseif verb == "bring" then state.order = Order.haul(hud, view.inbox, entry, Garages[rest])
    elseif verb == "to" and state.mode == "sell" then
        state.mode, state.buyer, state.price = "price", view.inbox.contacts[rest], Deal.field()
    elseif verb == "offer" then offer(view, hud, state)
    elseif verb == "withdraw" then hud:send("deal cancel")
    elseif verb == "to" then
        state.mode, hud.scroll = nil, 0
        request(view, hud, "lend", rest)
    elseif verb == "recall" and state.asked == rest then
        state.asked = nil
        request(view, hud, "recall", rest)
    elseif verb == "recall" then state.asked = rest end
end

function Berth.submit(view, hud)
    Berth.press("offer", view, hud)
end

return Berth
