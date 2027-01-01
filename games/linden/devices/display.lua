local Frame = require("games.linden.devices.frame")
local Phonebook = require("games.linden.social.phonebook")
local Icons = require("games.linden.devices.icons")
local Home = require("games.linden.devices.home")
local Apps = require("games.linden.devices.apps")
local Thread = require("games.linden.devices.thread")
local Call = require("games.linden.devices.call")
local Crew = require("games.linden.police.chart")
local Theme = require("games.linden.devices.theme")

local function header(ui, hud, view)
    local theme = ui.theme
    Icons.round(ui, "back", "back", 32, 57, 17, theme.round, theme.accent)
    Icons.round(ui, "close", "close", ui.w-32, 57, 17, theme.field, theme.ink)
    if hud.app == "thread" then
        local contact = view.inbox.contacts[hud.number]
        ui:area("contact " .. contact.number, 58, 36, ui.w-161, 44)
        ui:text(contact.name, 62, 48, 20, theme.ink, ui.w-165, nil, "bold")
        ui:text(contact.stranger and "Nicht gespeichert" or contact.number, 62, 69, 15, theme.soft)
        if Phonebook.reachable(contact) then Icons.round(ui, "dial", "call", ui.w-78, 57, 18, theme.primary) end
    else
        local app = Apps.screens[hud.app]
        ui:text(app.title, 62, app.kind and 48 or 57, app.kind and 21 or 23, theme.ink, ui.w-121, nil, "bold")
        if app.kind then ui:text(app.kind, 62, 69, 15, theme.soft, ui.w-121) end
    end
    overlay.rect(15, 85, ui.w-30, 1, 0, theme.stroke)
end

local directions = {"Norden", "Nordosten", "Osten", "Südosten", "Süden", "Südwesten", "Westen", "Nordwesten"}

local function bearing(pin, player)
    local x, z = pin.x - player.x, pin.z - player.z
    local distance = math.sqrt(x*x + z*z)
    if distance < 3 then return "Am Treffpunkt" end
    local n = math.floor(math.atan2(x, -z) * 4 / math.pi + 0.5) % 8 + 1
    return ("%.0f m nach %s"):format(distance, directions[n])
end

local function tabletMap(ui, map, view, time)
    map:screen(ui)
    local label = "Inselkarte"
    if map.pin then
        label = map.pin.name .. "   ·   " .. bearing(map.pin, view.me)
        local x = ui.w - 184
        local hover = ui:area("clear", x, 3, 92, 28)
        ui:text("Entfernen", x + 46, 17, 16, hover and ui.theme.ink or ui.theme.accent, 88, "center", "bold")
    end
    ui:text(label, ui.w/2, 17, 17, ui.theme.ink, ui.w-380, "center", "bold")
    overlay.push(0, map.top, 1)
    map.crew = Crew.collect(view)
    map:render(view.me, time)
    overlay.pop()
end

return function(hud, view, time)
    local dark = hud.memory:get("dark") == "1" and hud.app ~= "map"
    local kind = hud.desk and hud.device == "tablet" and "desk" or hud.device
    local ui = Frame.new(hud.fonts, kind, dark and Theme.dark or Theme.light)
    ui.time = view.stamp and os.date("!%H:%M", math.floor(view.stamp)) or os.date("%H:%M")
    hud.frame = ui
    ui:begin()
    if hud.app == "map" then
        tabletMap(ui, hud.map, view, time)
    elseif hud.app == "call" then
        Call.draw(ui, view, time)
    elseif hud.app == "home" then
        Home.draw(ui, view, hud)
    else
        header(ui, hud, view)
        if hud.app == "thread" then
            Thread.draw(ui, view.inbox.contacts[hud.number], hud, time)
        else
            Apps.screens[hud.app].draw(ui, view, hud, time)
        end
    end
    hud:bannerView(ui)
    ui:finish(hud.app == "home" or hud.app == "call")
end
