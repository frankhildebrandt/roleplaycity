local Actions = require("games.linden.economy.actions")
local Gamepad = require("games.linden.gamepad")
local Panel = require("games.linden.ui.panel")
local Places = require("games.linden.economy.places")
local Service = require("games.linden.service")

-- Name the till or the machine within reach. E opens it, unless a seat or a door comes first. Then the pockets do.
-- Check the same sight line as the till, even before the first inventory request.
return function(view, fonts)
    local p, inbox = view.me, view.inbox
    if not p or not p.state or not view.world or not inbox or not window.focused() then return end
    if inbox.paused or inbox.warning or inbox.call or p.boarding or p.state.aim or p.state.depth then return end
    local admin = inbox.admin
    if admin and (admin.debug or admin.mode ~= "off") then return end
    local site = not Actions.handsBusy(p) and Places[Places.at(view.world, p)]
    if not site then return end

    local direct = Service.at(view.world, p, {managed = true, players = view.players}) == "pockets"
    local button = direct and "E" or "Tab"
    if Gamepad.used() then button = direct and "X" or "Kreuz links" end
    local text = button .. "   ·   " .. site.name
    local w, h = window.size()
    local width = math.min(w - 96, fonts.bold:width(text, 15, 0) + 36)
    local height, bottom = 38, h - 16
    overlay.rect((w - width)/2, bottom - height, width, height, 10, 0xe0122028)
    Panel.label(fonts.bold, text, w/2, bottom - height/2, 15, 0xf5c777, width - 16, "center")
    return true
end
