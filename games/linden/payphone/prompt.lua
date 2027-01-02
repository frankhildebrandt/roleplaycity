-- The strip at a public telephone: the key that lifts the receiver, and how the call is going.
local Gamepad = require("games.linden.gamepad")
local Inbox = require("games.linden.payphone.inbox")
local Sites = require("games.linden.payphone.sites")
local hint = require("games.linden.ui.hint")

local function label(view)
    local call, key = view.inbox.call, Gamepad.used() and "X" or "E"
    if call and call.booth then
        local age = math.max(0, math.floor(clock.now() - call.at))
        local state = call.live and ("%02d:%02d"):format(math.floor(age / 60), age % 60) or "Es klingelt"
        return ("%s   ·   %s   ·   %s Auflegen"):format(call.contact.name, state, key)
    end
    return Inbox.said(view.inbox) or not call and Sites.at(view.world, view.me) and key .. "   ·   Telefonieren"
end

return function(view, fonts)
    local inbox, me = view.inbox, view.me
    if not inbox or not inbox.number or not me or not me.state or inbox.paused or inbox.warning then return false end
    local text = label(view)
    if text then hint(fonts.bold, text, 64) end
    return text and true or false
end
