local Night = require("games.linden.doors.night")
local Panel = require("games.linden.ui.panel")

-- In front of a shop that is closed for the night, tell where it still sells.
return function(view, fonts)
    local me, inbox = view.me, view.inbox
    if not me or not me.state or not view.world or not inbox or not window.focused() then return end
    if inbox.paused or inbox.warning or inbox.call or me.boarding or me.state.aim or me.state.device then return end
    local shop = Night.at(view.world, me)
    if not shop then return end
    local text = "Nachts geschlossen   ·   " .. shop.hatch.hint
    local w, h = window.size()
    local width = math.min(w - 96, fonts.bold:width(text, 15, 0) + 36)
    overlay.rect((w - width)/2, h - 54, width, 38, 10, 0xe0122028)
    Panel.label(fonts.bold, text, w/2, h - 35, 15, 0xf5c777, width - 16, "center")
    return true
end
