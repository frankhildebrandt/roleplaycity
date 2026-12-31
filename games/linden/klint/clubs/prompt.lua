local Actions = require("games.linden.economy.actions")
local Gamepad = require("games.linden.gamepad")
local Panel = require("games.linden.ui.panel")
local Places = require("games.linden.economy.places")
local bars = {}
for _, bar in ipairs(require("games.linden.klint.clubs.bars")) do
    bars[#bars+1] = Places[bar.id]
end

-- Check the same sight line as the till, even before the first inventory request.
return function(view, fonts)
    local p, inbox = view.me, view.inbox
    if not p or not p.state or not view.world or not inbox or not window.focused() then return end
    if inbox.paused or inbox.warning or inbox.call or p.boarding or p.state.aim or p.state.depth then return end
    local admin = inbox.admin
    if admin and (admin.debug or admin.mode ~= "off") then return end
    if Actions.handsBusy(p) or not Places.at(view.world, p, bars) then return end

    local text = Gamepad.used() and "Bestellen   ·   Kreuz links, linker Stick nach oben links, A"
        or "I, dann B   ·   Vor Ort bestellen"
    local w, h = window.size()
    local width = math.min(w - 96, fonts.bold:width(text, 15, 0) + 36)
    local height, bottom = 38, h - 16
    overlay.rect((w - width)/2, bottom - height, width, height, 10, 0xe0122028)
    Panel.label(fonts.bold, text, w/2, bottom - height/2, 15, 0xf5c777, width - 16, "center")
end
