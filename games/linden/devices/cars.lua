-- Berth lists the own and the borrowed cars with the place where they stand. The owner passes keys on and takes them back.
local Cars = require("games.linden.ownership.inbox")
local Dealers = require("games.linden.ownership.dealers")
local People = require("games.linden.devices.people")
local Phonebook = require("games.linden.social.phonebook")
local Widgets = require("games.linden.devices.widgets")
local nearby = require("games.linden.social.nearby")
local Berth = {title = "Berth", kind = "Deine Wagen", icon = "berth", color = 0x1f4b57, ink = 0xf3c969}

local function sheet(hud)
    return hud:sheet("cars")
end

function Berth.open(_, hud)
    local state = sheet(hud)
    if state.mode then state.mode = nil else state.plate = nil end
    state.asked = nil
end

function Berth.back(hud)
    return sheet(hud).plate and "cars" or "home"
end

local function place(entry, view)
    if not entry.car then
        local garage = Dealers[entry.garage]
        return garage.name .. "  ·  " .. garage.place
    end
    local car = Cars.located(entry, view.world.vehicles)
    if not car then return "Unterwegs" end
    if view.me.state.car == car.id then return "Du sitzt darin" end
    return ("Unterwegs  ·  %d m entfernt"):format(math.sqrt((car.x - view.me.x)^2 + (car.z - view.me.z)^2))
end

local function plate(ui, text, x, y, w, h)
    overlay.rect(x, y, w, h, h * 0.16, 0x14252a)
    overlay.rect(x + 1.5, y + 1.5, w - 3, h - 3, h * 0.13, 0xfff8de)
    overlay.rect(x + 1.5, y + 1.5, w * 0.1, h - 3, h * 0.13, 0x2f5f9e)
    ui:text(text, x + w * 0.55, y + h / 2, h * 0.62, 0x14252a, w * 0.84, "center", "bold")
end

local function overview(ui, view, hud)
    local list = view.inbox.cars.list
    if #list == 0 then
        return Widgets.empty(ui, "Noch kein eigener Wagen", "Im Autohaus am Osttor und auf Klint gibt es welche.", 170)
    end
    Widgets.list(ui, hud, list, 97, ui.h - 40, 66, function(entry, x, y, w)
        Widgets.row(ui, "@car " .. entry.plate, x, y, w, 66)
        plate(ui, entry.plate, x + 6, y + 19, 92, 27)
        ui:text(entry.spec.name .. (entry.mine and "" or "  ·  geliehen"), x + 110, y + 22, 18, ui.theme.ink, w - 116, nil, "bold")
        ui:text(place(entry, view), x + 110, y + 44, 15, ui.theme.soft, w - 116)
    end)
end

local function holders(ui, hud, entry, asked, top)
    if #entry.holders == 0 then
        local x, w = Widgets.column(ui, 420)
        return ui:text("Nur du hast einen Schlüssel.", x + w / 2, top + 18, 16, ui.theme.soft, w, "center")
    end
    Widgets.list(ui, hud, entry.holders, top, ui.h - 40, 52, function(person, x, y, w)
        Widgets.row(ui, nil, x, y, w, 52)
        People.face(ui, person, x + 24, y + 25, 17)
        ui:text(person.name, x + 50, y + 25, 17, ui.theme.ink, w - 170, nil, "bold")
        ui:button("@recall " .. person.number, asked == person.number and "Sicher?" or "Zurückholen", x + w - 110, y + 9, 106, 34,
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
    ui:text(place(entry, view), ui.w / 2, 205, 16, ui.theme.soft, w, "center")
    ui:button("@map", "Auf der Karte zeigen", x, 226, w, 42)
    if not entry.mine then
        return ui:text("Dir wurde ein Schlüssel geliehen.", ui.w / 2, 292, 16, ui.theme.soft, w, "center")
    end
    Widgets.quiet(ui, "@lend", "Schlüssel weitergeben", x, 276, w, 42)
    local failed = answer(view, state)
    if failed then ui:text(failed, ui.w / 2, 334, 15, ui.theme.warn, w, "center") end
    holders(ui, hud, entry, state.asked, 346)
end

local function recipients(view, entry)
    local list, known = {}, {}
    for _, person in ipairs(entry.holders) do known[person.number] = true end
    for _, person in ipairs(Phonebook.sorted(view.inbox)) do
        local peer = person.slot and not person.stranger and not known[person.number] and view.players[person.slot]
        if peer and nearby(view.world, view.me, peer) then list[#list + 1] = person end
    end
    return list
end

local function lending(ui, view, hud, entry)
    ui:text("Wer darf " .. entry.plate .. " fahren?", ui.w / 2, 106, 17, ui.theme.soft, ui.w - 30, "center")
    local list = recipients(view, entry)
    if #list == 0 then return Widgets.empty(ui, "Kein Kontakt in der Nähe", "Ihr müsst nah beieinander stehen.", 170) end
    Widgets.list(ui, hud, list, 124, ui.h - 40, 58, function(person, x, y, w)
        Widgets.row(ui, "@to " .. person.number, x, y, w, 58)
        People.face(ui, person, x + 24, y + 28, 19)
        ui:text(person.name, x + 53, y + 28, 18, ui.theme.ink, w - 60, nil, "bold")
    end)
end

function Berth.draw(ui, view, hud)
    local state = sheet(hud)
    local entry = view.inbox.cars:find(state.plate)
    if not entry then return overview(ui, view, hud) end
    if state.mode then return lending(ui, view, hud, entry) end
    detail(ui, view, hud, entry, state)
end

local function request(view, hud, verb, number)
    local state = sheet(hud)
    state.sent, state.last = true, view.inbox.cars.reply
    hud:send(("cars %s %s %s"):format(verb, number, state.plate))
end

local function locate(view, hud, entry)
    local spot = Cars.located(entry, view.world.vehicles) or Dealers[entry.garage]
    hud:show("map", view, nil, {x = spot.x, z = spot.z, name = entry.plate})
end

function Berth.press(action, view, hud)
    local state = sheet(hud)
    local verb, rest = action:match("^(%l+) ?(.*)$")
    if verb == "car" then
        state.plate, state.sent, hud.scroll = rest, nil, 0
        return
    end
    local entry = view.inbox.cars:find(state.plate)
    if not entry then return end
    if verb == "map" then return locate(view, hud, entry) end
    if verb == "lend" then state.mode, hud.scroll = "lend", 0
    elseif verb == "to" then
        state.mode, hud.scroll = nil, 0
        request(view, hud, "lend", rest)
    elseif verb == "recall" and state.asked == rest then
        state.asked = nil
        request(view, hud, "recall", rest)
    elseif verb == "recall" then state.asked = rest end
end

return Berth
