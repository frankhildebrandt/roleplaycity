-- The city rents its flats, garages and containers here: the own contracts with their keys, the bell, whatever is for rent
-- in front of somebody, and everything that is free.
local Homes = require("games.linden.tenancy.inbox")
local Money = require("games.linden.economy.money")
local Order = require("games.linden.ownership.order")
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Stock = require("games.linden.klint.homes.stock")
local Units = require("games.linden.tenancy.units")
local Widgets = require("games.linden.devices.widgets")
local counter = require("games.linden.tenancy.cupboard").counter
local nearby = require("games.linden.social.nearby")
local rent = require("games.linden.tenancy.rent").quote
local App = {title = "Wohnen", kind = "Mieten und Schlüssel", icon = "house", color = 0x35604a, ink = 0xf4ead0}
local term = 30 * 24 * 3600

local classes = {slum = "Einfachst", arm = "Einfach", mittel = "Solide", gehoben = "Gehoben", reich = "Luxus"}
local words = {
    taken = "Das hat schon jemand gemietet.", many = "Mehr als 6 Verträge gibt es nicht.",
    far = "Dafür musst du direkt davor stehen.", early = "Du hast schon im Voraus verlängert.",
    over = "Der Mietvertrag ist abgelaufen.", changed = "Miete oder Guthaben geändert. Bitte erneut prüfen.",
    lost = "Keine Antwort. Prüfe, ob der Vertrag da ist.",
}

local function sheet(hud)
    return hud:sheet("homes")
end

function App.open(_, hud)
    local state = sheet(hud)
    if state.order then state.order = nil elseif state.mode then state.mode = nil else state.unit = nil end
    state.asked, state.sent = nil, nil
end

function App.back(hud)
    local state = sheet(hud)
    return (state.order or state.mode or state.unit) and "homes" or "home"
end

function App.badge(inbox)
    return inbox.homes:badge()
end

local function size(unit)
    if unit.shelves then return ("%s  ·  %d m²  ·  %d Regale"):format(unit.form, unit.area, unit.shelves) end
    return ("%s  ·  %d Zimmer  ·  %d m²"):format(unit.form, unit.rooms, unit.area)
end

local function day(left)
    return os.date("%d.%m.%Y", math.floor(clock.unix() + left))
end

local function text(ui, value, y, big, color)
    local _, w = Widgets.column(ui, 420)
    ui:text(value, ui.w / 2, y, big, color or ui.theme.soft, w, "center", big > 17 and "bold" or nil)
end

-- Why the last request on this page failed.
local function answer(view, state)
    local reply = view.inbox.homes.reply
    return state.sent and reply and reply ~= state.last and reply.reason
end

local function bell(ui, ring)
    local x, w = Widgets.column(ui, 420)
    local unit = Units.get(ring.id)
    text(ui, "Es klingelt", 150, 25, ui.theme.ink)
    text(ui, ring.name, 192, 20, ui.theme.ink)
    text(ui, unit and Units.name(unit) or "", 218, 16)
    ui:button("@admit " .. ring.ticket, "Einlassen", x, 252, w, 48)
    Widgets.quiet(ui, "@decline " .. ring.ticket, "Ablehnen", x, 310, w, 44)
end

local function review(ui, order)
    local x, w = Widgets.column(ui, 420)
    text(ui, Units.name(order.entry), 122, 18, ui.theme.ink)
    for i, line in ipairs(order:lines()) do
        local y = 112 + i * 42
        Widgets.row(ui, nil, x, y, w, 42)
        ui:text(line[1], x + 8, y + 21, 16, ui.theme.soft, w * 0.4)
        ui:text(line[2], x + w - 8, y + 21, 17, ui.theme.ink, w * 0.56, "right", "bold")
    end
    if order.note then text(ui, order.note, 386, 15, ui.theme.warn) end
    ui:button("@pay", order.waiting and "Einen Moment ..." or order.label, x, 404, w, 44)
end

-- Everybody else with a key.
local function keys(ui, hud, inbox, entry, asked, top)
    local list = {}
    for _, number in ipairs(entry.holders) do
        list[#list + 1] = Phonebook.find(inbox, number) or {number = number, name = number}
    end
    Widgets.list(ui, hud, list, top, ui.h - 40, 52, function(item, x, y, w)
        Widgets.row(ui, nil, x, y, w, 52)
        People.face(ui, item, x + 24, y + 25, 17)
        ui:text(item.name, x + 50, y + 25, 17, ui.theme.ink, w - 170, nil, "bold")
        ui:button("@recall " .. item.number, asked == item.number and "Sicher?" or "Zurückholen", x + w - 110, y + 9, 106, 34,
            ui.theme.quiet, ui.theme.ink)
    end)
end

local function contract(ui, view, hud, state, entry)
    local x, w = Widgets.column(ui, 420)
    local left, half = entry.ends - clock.now(), (w - 10) / 2
    text(ui, Units.name(entry.unit), 122, 20, ui.theme.ink)
    text(ui, size(entry.unit), 147, 16)
    text(ui, ("Noch %s, bis %s"):format(Homes.left(entry), day(left)), 170, 16, left < 72 * 3600 and ui.theme.warn)
    ui:button("@map " .. entry.unit.id, "Karte", x, 190, half, 42)
    if left <= term then ui:button("@extend", "Verlängern", x + half + 10, 190, half, 42) end
    Widgets.quiet(ui, "@lend", "Schlüssel geben", x, 240, half, 42)
    Widgets.quiet(ui, "@quit", state.asked == "quit" and "Ohne Erstattung?" or entry.unit.shelves and "Kündigen" or "Ausziehen",
        x + half + 10, 240, half, 42)
    local failed = answer(view, state)
    if failed then text(ui, failed, 298, 15, ui.theme.warn) end
    keys(ui, hud, view.inbox, entry, state.asked, 314)
end

-- What somebody stands in front of or inside of, if they could rent it.
local function here(view)
    local unit = Units.at(view.world, view.me)
    return unit and not view.inbox.homes.city[unit.id] and unit or nil
end

-- Returns where the next part of the page begins.
local function offer(ui, unit, top)
    local x, w = Widgets.column(ui, 420)
    text(ui, Units.name(unit), top + 14, 20, ui.theme.ink)
    text(ui, size(unit), top + 39, 16)
    if not unit.shelves then
        text(ui, ("%s  ·  %s"):format(classes[unit.category] or "Solide", unit.furnished and "möbliert" or "leer"), top + 60, 16)
    end
    ui:button("@rent " .. unit.id, "Für " .. Money.format(rent(unit)) .. " mieten", x, top + 78, w, 44)
    return top + 136
end

-- The own contracts, what waits at the City Hall, and everything somebody else gave a key to.
local function rented(ui, view, hud, top)
    local homes, unit = view.inbox.homes, here(view)
    if unit then top = offer(ui, unit, top) end
    local list = homes:contracts()
    if homes.waiting[1] then table.insert(list, 1, {counter = true}) end
    for _, entry in pairs(homes.keys) do if not entry.mine then list[#list + 1] = entry end end
    if #list == 0 then
        if unit then return end
        Widgets.empty(ui, "Noch nichts gemietet", "Stell dich vor eine freie Tür oder sieh dich um.", 180)
        local x, w = Widgets.column(ui, 420)
        ui:button("@tab 2", "Freie Wohnungen", x, 232, w, 44)
        return Widgets.quiet(ui, "@tab 3", "Garagen und Container", x, 286, w, 44)
    end
    Widgets.list(ui, hud, list, top, ui.h - 40, 58, function(entry, x, y, w)
        local title, line, press, late = "Deine Sachen warten", counter.name .. ", Schalter im Erdgeschoss", "@counter", false
        if entry.unit then
            title, press = Units.name(entry.unit), (entry.mine and "@unit " or "@map ") .. entry.unit.id
            line = entry.mine and entry.unit.form .. "  ·  Noch " .. Homes.left(entry) or "Du hast einen Schlüssel"
            late = entry.mine and entry.ends - clock.now() < 72 * 3600
        end
        Widgets.row(ui, press, x, y, w, 58)
        ui:text(title, x + 8, y + 20, 18, ui.theme.ink, w - 16, nil, "bold")
        ui:text(line, x + 8, y + 41, 15, late and ui.theme.warn or ui.theme.soft, w - 16)
    end)
end

-- The houses with something free, the nearest one first.
local function vacancies(view, houses)
    local list, me, city = {}, view.me, view.inbox.homes.city
    for _, b in ipairs(houses) do
        local entry = {building = b, free = 0, cents = math.huge, least = math.huge, most = 0}
        for _, unit in ipairs(b.units) do
            if not city[unit.id] then
                entry.free, entry.cents = entry.free + 1, math.min(entry.cents, rent(unit))
                entry.least, entry.most = math.min(entry.least, unit.area), math.max(entry.most, unit.area)
            end
        end
        entry.distance = math.sqrt((b.x - me.x)^2 + (b.z - me.z)^2)
        if entry.free > 0 then list[#list + 1] = entry end
    end
    table.sort(list, function(a, b)
        if a.distance ~= b.distance then return a.distance < b.distance end
        return a.building.id < b.building.id
    end)
    return list
end

local function free(ui, view, hud, houses, top)
    local list = vacancies(view, houses)
    if #list == 0 then return Widgets.empty(ui, "Alles vermietet", "Schau später noch einmal vorbei.", 180) end
    Widgets.list(ui, hud, list, top, ui.h - 40, 58, function(entry, x, y, w)
        local b, d = entry.building, entry.distance
        Widgets.row(ui, "@house " .. b.id, x, y, w, 58)
        ui:text(b.address, x + 8, y + 20, 18, ui.theme.ink, w - 90, nil, "bold")
        local area = math.floor(entry.least) < math.floor(entry.most) and ("%d-%d"):format(entry.least, entry.most)
            or ("%d"):format(entry.least)
        ui:text(("%d frei  ·  %s m²  ·  ab %d EUR"):format(entry.free, area, entry.cents / 100), x + 8, y + 41, 15,
            ui.theme.soft, w - 16)
        local away = d < 1000 and ("%d m"):format(d) or (("%.1f km"):format(d / 1000):gsub("%.", ","))
        ui:text(away, x + w - 8, y + 20, 16, ui.theme.soft, 78, "right")
    end)
end

local function lending(ui, view, hud, own)
    text(ui, "Wer bekommt einen Schlüssel?", 106, 17)
    local list, known = {}, {}
    for _, number in ipairs(own.holders) do known[number] = true end
    for _, person in ipairs(Phonebook.sorted(view.inbox)) do
        local peer = person.slot and not person.stranger and not known[person.number] and view.players[person.slot]
        if peer and nearby(view.world, view.me, peer) then list[#list + 1] = person end
    end
    if #list == 0 then return Widgets.empty(ui, "Kein Kontakt in der Nähe", "Ihr müsst nah beieinander stehen.", 170) end
    Widgets.list(ui, hud, list, 124, ui.h - 40, 58, function(person, x, y, w)
        Widgets.row(ui, "@to " .. person.number, x, y, w, 58)
        People.face(ui, person, x + 24, y + 28, 19)
        ui:text(person.name, x + 53, y + 28, 18, ui.theme.ink, w - 60, nil, "bold")
    end)
end

function App.draw(ui, view, hud)
    local state, homes = sheet(hud), view.inbox.homes
    if state.order then
        state.order:sync()
        if not state.order.done then return review(ui, state.order) end
        state.order, state.sent = nil, nil
    end
    if homes.rings[1] then return bell(ui, homes.rings[1]) end
    local entry = homes.keys[state.unit]
    if entry and entry.mine then
        if state.mode then return lending(ui, view, hud, entry) end
        return contract(ui, view, hud, state, entry)
    end
    state.unit, state.mode = nil, nil
    local top = Widgets.tabs(ui, {"Gemietet", "Wohnungen", "Lager"}, state.tab or 1, 97)
    if state.tab == 2 then return free(ui, view, hud, Stock.all(), top) end
    if state.tab == 3 then return free(ui, view, hud, Units.stores, top) end
    rented(ui, view, hud, top)
end

local function request(view, hud, message)
    local state = sheet(hud)
    state.sent, state.last, state.asked = true, view.inbox.homes.reply, nil
    hud:send("homes " .. message)
end

local function order(view, hud, unit, left, action, label)
    local state = sheet(hud)
    local function quote()
        local cents = rent(unit)
        return cents, ("home %d %s"):format(cents, action)
    end
    state.order = Order.priced(hud, view.inbox, unit, quote,
        {unit.shelves and {"Platz", unit.shelves .. " Regale"} or {"Ausstattung", classes[unit.category] or "Solide"},
            {"Mietzeit", "30 Tage"}, {"Bis", day(left + term)}}, words)
    state.order.label = label
end

local function locate(view, hud, spot, name)
    hud:show("map", view, nil, {x = spot.x, z = spot.z, name = name})
end

local presses = {}

function presses.tab(_, hud, rest) sheet(hud).tab, hud.scroll = tonumber(rest), 0 end
function presses.counter(view, hud) locate(view, hud, counter, counter.name) end
function presses.admit(view, hud, ticket) request(view, hud, "admit " .. ticket) end
function presses.decline(view, hud, ticket) request(view, hud, "decline " .. ticket) end

function presses.unit(_, hud, id) sheet(hud).unit, sheet(hud).asked, sheet(hud).sent, hud.scroll = id, nil, nil, 0 end

function presses.map(view, hud, id)
    local unit = Units.get(id)
    if unit then locate(view, hud, Units.spot(unit), unit.building.address) end
end

function presses.house(view, hud, id)
    for _, houses in ipairs({Stock.all(), Units.stores}) do
        for _, b in ipairs(houses) do if b.id == id then return locate(view, hud, b, b.address) end end
    end
end

function presses.rent(view, hud, id)
    local unit = here(view)
    if unit and unit.id == id then order(view, hud, unit, 0, "rent " .. id, "Jetzt mieten") end
end

function presses.extend(view, hud)
    local entry = view.inbox.homes.keys[sheet(hud).unit]
    if entry then order(view, hud, entry.unit, entry.ends - clock.now(), "extend " .. entry.unit.id, "Jetzt verlängern") end
end

function presses.pay(_, hud)
    local current = sheet(hud).order
    if current then current:pay() end
end

function presses.lend(_, hud) sheet(hud).mode, hud.scroll = "lend", 0 end

function presses.to(view, hud, number)
    sheet(hud).mode, hud.scroll = nil, 0
    request(view, hud, ("lend %s %s"):format(sheet(hud).unit, number))
end

-- What cannot be undone asks once more.
function presses.recall(view, hud, number)
    local state = sheet(hud)
    if state.asked == number then return request(view, hud, ("recall %s %s"):format(state.unit, number)) end
    state.asked = number
end

function presses.quit(view, hud)
    local state = sheet(hud)
    if state.asked == "quit" then return request(view, hud, "quit " .. state.unit) end
    state.asked = "quit"
end

function App.press(action, view, hud)
    local verb, rest = action:match("^(%l+) ?(.*)$")
    if presses[verb] then presses[verb](view, hud, rest) end
end

return App
