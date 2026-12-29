local Frame = require("games.linden.devices.frame")
local Icons = require("games.linden.devices.icons")
local Home = require("games.linden.devices.home")
local Apps = require("games.linden.devices.apps")
local Thread = require("games.linden.devices.thread")
local Call = require("games.linden.devices.call")
local ink, soft, teal = 0x112f39, 0x526975, 0x116c61

local function header(ui, hud, view)
    Icons.round(ui, "back", "back", 32, 57, 17, 0xdfeae7, teal)
    Icons.round(ui, "close", "close", ui.w-32, 57, 17, 0xe7eeed, ink)
    if hud.app == "thread" then
        local contact = view.inbox:thread(hud.number)
        local space = ui.w - (contact.saved and contact.slot and 204 or 165)
        local note = contact.number .. (not contact.slot and contact.saved and "  ·  Offline" or "")
        if contact.group then
            note = contact.memberLabel
            Icons.round(ui, "members", "groups", ui.w-78, 57, 18, teal)
        elseif contact.saved then
            Icons.round(ui, "block", "more", ui.w-(contact.slot and 122 or 78), 57, 17, 0xdfeae7, teal)
        end
        ui:text(contact.name, 60, 48, 20, ink, space, nil, "bold")
        ui:text(note, 60, 69, 15, soft, space)
        if contact.slot then Icons.round(ui, "dial", "call", ui.w-78, 57, 18, teal) end
    else
        ui:text(Apps.screens[hud.app].title, 62, 57, 23, ink, ui.w-121, nil, "bold")
    end
    overlay.rect(15, 85, ui.w-30, 1, 0, 0xd6e0df)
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
        ui:text("Entfernen", x + 46, 17, 16, hover and ink or teal, 88, "center", "bold")
    end
    ui:text(label, ui.w/2, 17, 17, ink, ui.w-380, "center", "bold")
    overlay.push(0, map.top, 1)
    map:render(view.me, time)
    overlay.pop()
end

return function(hud, view, time)
    local ui = Frame.new(hud.fonts, hud.device)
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
            Thread.draw(ui, view.inbox:thread(hud.number), hud, time)
        else
            Apps.screens[hud.app].draw(ui, view, hud, time)
        end
    end
    hud:bannerView(ui)
    ui:finish(hud.app == "home" or hud.app == "call")
end
