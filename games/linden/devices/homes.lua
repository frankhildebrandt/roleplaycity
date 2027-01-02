-- The city rents its flats here: the own contract with its keys, the bell, the flat in front of somebody and all free ones.
local Access = require("games.linden.klint.homes.access")
local Homes = require("games.linden.tenancy.inbox")
local Money = require("games.linden.economy.money")
local Order = require("games.linden.ownership.order")
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Spot = require("games.linden.tenancy.spot")
local Stock = require("games.linden.klint.homes.stock")
local Widgets = require("games.linden.devices.widgets")
local counter = require("games.linden.tenancy.cupboard").counter
local nearby = require("games.linden.social.nearby")
local rent = require("games.linden.tenancy.rent").quote
local App = {title = "Wohnen", kind = "Mieten und Schlüssel", icon = "house", color = 0x35604a, ink = 0xf4ead0}
local term = 30 * 24 * 3600

local classes = {slum = "Einfachst", arm = "Einfach", mittel = "Solide", gehoben = "Gehoben", reich = "Luxus"}
local words = {
    taken = "Diese Wohnung ist schon vergeben.", single = "Du hast schon eine Wohnung gemietet.",
    far = "Dafür musst du an der Wohnung stehen.", early = "Du hast schon im Voraus verlängert.",
    over = "Der Mietvertrag ist abgelaufen.", changed = "Miete oder Guthaben geändert. Bitte erneut prüfen.",
    lost = "Keine Antwort. Prüfe, ob der Vertrag da ist.",
}

local function sheet(hud)
    return hud:sheet("homes")
end

function App.open(_, hud)
    local state = sheet(hud)
    if state.order then state.order = nil else state.mode = nil end
    state.asked, state.sent = nil, nil
end

function App.back(hud)
    local state = sheet(hud)
    return (state.order or state.mode) and "homes" or "home"
end

function App.badge(inbox)
    return inbox.homes:badge()
end

local function size(unit)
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
    local unit = Stock.units[ring.id]
    text(ui, "Es klingelt", 150, 25, ui.theme.ink)
    text(ui, ring.name, 192, 20, ui.theme.ink)
    text(ui, unit and Spot.name(unit) or "", 218, 16)
    ui:button("@admit " .. ring.ticket, "Einlassen", x, 252, w, 48)
    Widgets.quiet(ui, "@decline " .. ring.ticket, "Ablehnen", x, 310, w, 44)
end

local function review(ui, order)
    local x, w = Widgets.column(ui, 420)
    text(ui, Spot.name(order.entry), 122, 18, ui.theme.ink)
    for i, line in ipairs(order:lines()) do
        local y = 112 + i * 42
        Widgets.row(ui, nil, x, y, w, 42)
        ui:text(line[1], x + 8, y + 21, 16, ui.theme.soft, w * 0.4)
        ui:text(line[2], x + w - 8, y + 21, 17, ui.theme.ink, w * 0.56, "right", "bold")
    end
    if order.note then text(ui, order.note, 386, 15, ui.theme.warn) end
    ui:button("@pay", order.waiting and "Einen Moment ..." or order.label, x, 404, w, 44)
end

-- People with a key to the own flat, then the flats somebody else gave a key to.
local function keys(ui, hud, inbox, asked, top)
    local homes, list = inbox.homes, {}
    for _, number in ipairs(homes.own and homes.own.holders or {}) do
        list[#list + 1] = Phonebook.find(inbox, number) or {number = number, name = number}
    end
    for _, entry in pairs(homes.keys) do if not entry.mine then list[#list + 1] = entry end end
    Widgets.list(ui, hud, list, top, ui.h - 40, 52, function(item, x, y, w)
        if item.unit then
            Widgets.row(ui, "@map " .. item.unit.id, x, y, w, 52)
            ui:text(Spot.name(item.unit), x + 8, y + 17, 17, ui.theme.ink, w - 16, nil, "bold")
            return ui:text("Du hast einen Schlüssel", x + 8, y + 37, 15, ui.theme.soft, w - 16)
        end
        Widgets.row(ui, nil, x, y, w, 52)
        People.face(ui, item, x + 24, y + 25, 17)
        ui:text(item.name, x + 50, y + 25, 17, ui.theme.ink, w - 170, nil, "bold")
        ui:button("@recall " .. item.number, asked == item.number and "Sicher?" or "Zurückholen", x + w - 110, y + 9, 106, 34,
            ui.theme.quiet, ui.theme.ink)
    end)
end

local function contract(ui, view, hud, state)
    local homes = view.inbox.homes
    local own, x, w = homes.own, Widgets.column(ui, 420)
    local left, half = own.ends - clock.now(), (w - 10) / 2
    text(ui, Spot.name(own.unit), 164, 20, ui.theme.ink)
    text(ui, size(own.unit), 189, 16)
    text(ui, ("Noch %s, bis %s"):format(Homes.left(own), day(left)), 212, 16, left < 72 * 3600 and ui.theme.warn)
    ui:button("@map " .. own.unit.id, "Karte", x, 232, half, 42)
    if left <= term then ui:button("@extend", "Verlängern", x + half + 10, 232, half, 42) end
    Widgets.quiet(ui, "@lend", "Schlüssel geben", x, 282, half, 42)
    Widgets.quiet(ui, "@quit", state.asked == "quit" and "Ohne Erstattung?" or "Ausziehen", x + half + 10, 282, half, 42)
    local failed = answer(view, state)
    if failed then text(ui, failed, 340, 15, ui.theme.warn) end
    keys(ui, hud, view.inbox, state.asked, 352)
end

-- The flat around somebody or behind the door in front of them, if they could rent it.
local function here(view)
    local unit = Access.flat(view.world, view.me)
    return unit and not view.inbox.homes.city[unit.id] and unit or nil
end

local function home(ui, view, hud, state)
    local homes, x, w = view.inbox.homes, Widgets.column(ui, 420)
    if homes.own then return contract(ui, view, hud, state) end
    local unit, top = here(view), 290
    if unit then
        text(ui, Spot.name(unit), 164, 20, ui.theme.ink)
        text(ui, size(unit), 189, 16)
        text(ui, ("%s  ·  %s"):format(classes[unit.category] or "Solide", unit.furnished and "möbliert" or "leer"), 210, 16)
        ui:button("@rent " .. unit.id, "Für " .. Money.format(rent(unit)) .. " mieten", x, 232, w, 44)
    else
        Widgets.empty(ui, "Noch keine Wohnung", "Stell dich vor eine freie Tür oder sieh sie dir an.", 180)
        ui:button("@tab 2", "Freie Wohnungen", x, 232, w, 44)
    end
    if homes.stored then
        Widgets.row(ui, "@counter", x, top, w, 58)
        ui:text("Deine Sachen warten", x + 8, top + 19, 17, ui.theme.ink, w - 16, nil, "bold")
        ui:text(counter.name .. ", Schalter im Erdgeschoss", x + 8, top + 41, 15, ui.theme.soft, w - 16)
        top = top + 66
    end
    keys(ui, hud, view.inbox, state.asked, top)
end

-- The houses with free flats, the nearest one first.
local function vacancies(view)
    local list, me, city = {}, view.me, view.inbox.homes.city
    for _, b in ipairs(Stock.all()) do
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

local function free(ui, view, hud, top)
    Widgets.list(ui, hud, vacancies(view), top, ui.h - 40, 58, function(entry, x, y, w)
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
    if state.mode and homes.own then return lending(ui, view, hud, homes.own) end
    local top = Widgets.tabs(ui, {"Zuhause", "Frei"}, state.tab or 1, 97)
    if state.tab == 2 then return free(ui, view, hud, top) end
    home(ui, view, hud, state)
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
        {{"Ausstattung", classes[unit.category] or "Solide"}, {"Mietzeit", "30 Tage"}, {"Bis", day(left + term)}}, words)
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

function presses.map(view, hud, id)
    local unit = Stock.units[id]
    if unit then locate(view, hud, unit.building, unit.building.address) end
end

function presses.house(view, hud, id)
    for _, b in ipairs(Stock.all()) do if b.id == id then return locate(view, hud, b, b.address) end end
end

function presses.rent(view, hud, id)
    local unit = here(view)
    if unit and unit.id == id then order(view, hud, unit, 0, "rent " .. id, "Jetzt mieten") end
end

function presses.extend(view, hud)
    local own = view.inbox.homes.own
    if own then order(view, hud, own.unit, own.ends - clock.now(), "extend", "Jetzt verlängern") end
end

function presses.pay(_, hud)
    local current = sheet(hud).order
    if current then current:pay() end
end

function presses.lend(_, hud) sheet(hud).mode, hud.scroll = "lend", 0 end

function presses.to(view, hud, number)
    sheet(hud).mode, hud.scroll = nil, 0
    request(view, hud, "lend " .. number)
end

-- What cannot be undone asks once more.
function presses.recall(view, hud, number)
    local state = sheet(hud)
    if state.asked == number then return request(view, hud, "recall " .. number) end
    state.asked = number
end

function presses.quit(view, hud)
    local state = sheet(hud)
    if state.asked == "quit" then return request(view, hud, "quit") end
    state.asked = "quit"
end

function App.press(action, view, hud)
    local verb, rest = action:match("^(%l+) ?(.*)$")
    if presses[verb] then presses[verb](view, hud, rest) end
end

return App
