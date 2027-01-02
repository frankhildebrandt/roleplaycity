-- AirShare passes the own number and the name from the phone profile to somebody nearby, who answers with theirs.
local nearby = require("games.linden.social.nearby")
local People = require("games.linden.devices.people")
local Profile = require("games.linden.devices.profile")
local Icons = require("games.linden.devices.icons")
local Widgets = require("games.linden.devices.widgets")
local AirShare = {title = "AirShare", kind = "Kontakt weitergeben", icon = "airshare", color = 0x2c6e8e}

function AirShare.badge(inbox) return inbox.invite and 1 or 0 end

function AirShare.open(_, hud, from)
    if from.app == "contacts" or from.app == "home" then hud:sheet("airshare").from = from.app end
end

function AirShare.back(hud) return hud:sheet("airshare").from or "home" end

local function candidates(view)
    local list, known = {}, {}
    for _, contact in pairs(view.inbox.contacts) do
        if contact.slot and not contact.stranger then known[contact.slot] = true end
    end
    local me = view.me
    for id, p in pairs(view.players) do
        if id ~= me.id and not known[id] then
            local d = nearby(view.world, me, p)
            if d then
                local angle = math.atan2(p.x - me.x, me.z - p.z) - view.yaw
                local bearing = math.floor((angle + math.pi/4)/(math.pi/2)) % 4
                local where = ({"Vor dir", "Rechts von dir", "Hinter dir", "Links von dir"})[bearing + 1]
                list[#list + 1] = {slot = id, distance = d, direction = where}
            end
        end
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)
    return list
end

-- What the other phone is about to receive, with the way to change it.
local function own(ui, view, x, top, w)
    local name, label = Profile.shown(view.inbox.offered or view.inbox.profile or view.name)
    overlay.rect(x, top, w, 118, 16, ui.theme.panel)
    ui:text("Du gibst weiter", x + 14, top + 17, 15, ui.theme.soft, w - 28, nil, "bold")
    People.face(ui, {name = name or view.inbox.number or "-", number = view.inbox.number}, x + 33, top + 48, 18)
    ui:text(label, x + 62, top + 39, 19, name and ui.theme.ink or ui.theme.soft, w - 76, nil, "bold")
    ui:text(view.inbox.number or "-", x + 62, top + 60, 16, ui.theme.soft, w - 76)
    if view.inbox.offered then Widgets.quiet(ui, "cancel", "Anfrage zurückziehen", x + 12, top + 76, w - 24, 34)
    else Widgets.quiet(ui, "profile", "Profil ändern", x + 12, top + 76, w - 24, 34) end
    return top + 132
end

local function invitation(ui, ask, x, top, w)
    overlay.rect(x, top, w, 104, 16, ui.theme.panel)
    ui:text(ask.name, x + 14, top + 20, 21, ui.theme.ink, w - 28, nil, "bold")
    ui:text("Möchte Nummern tauschen", x + 14, top + 42, 16, ui.theme.soft, w - 28)
    local half = (w - 34) / 2
    Widgets.quiet(ui, "decline " .. ask.number, "Ablehnen", x + 12, top + 57, half, 37)
    ui:button("agree " .. ask.number, "Annehmen", x + w - half - 12, top + 57, half, 37)
    return top + 118
end

local function person(ui, item, x, y, w)
    Widgets.row(ui, "offer " .. item.slot, x, y, w, 60)
    Icons.draw("contacts", x + 25, y + 28, 29, ui.theme.accent)
    ui:text(item.direction, x + 55, y + 21, 18, ui.theme.ink, w - 110, nil, "bold")
    ui:text(("%.1f m"):format(item.distance):gsub("%.", ","), x + 55, y + 41, 16, ui.theme.soft)
    ui:text("Tauschen", x + w - 7, y + 30, 16, ui.theme.accent, 72, "right", "bold")
end

function AirShare.draw(ui, view, hud)
    local x, w = Widgets.column(ui)
    local top = 97
    if view.inbox.invite then top = invitation(ui, view.inbox.invite, x, top, w) end
    top = own(ui, view, x, top, w)
    if view.inbox.offered then return Widgets.empty(ui, "Anfrage gesendet", "Warte, bis die andere Person zustimmt.", top + 42) end
    if view.inbox.invite then return end
    ui:text("In deiner Nähe", x + 3, top + 4, 16, ui.theme.soft, w, nil, "bold")
    local list = candidates(view)
    if #list == 0 then return Widgets.empty(ui, "Niemand in Reichweite", "Geh in Sichtweite auf 3 m heran.", top + 52) end
    Widgets.list(ui, hud, list, top + 18, ui.h - 40, 60, function(item, left, y, width) person(ui, item, left, y, width) end)
end

return AirShare
