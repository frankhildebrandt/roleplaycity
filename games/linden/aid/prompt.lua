-- The hint at somebody who needs help, the progress of a measure and its result.
local Gamepad = require("games.linden.gamepad")
local Handle = require("games.linden.handle")
local Panel = require("games.linden.ui.panel")
local Reach = require("games.linden.aid.reach")
local stretcher = require("games.linden.aid.litter.prompt")
local Prompt = {}

-- One line above the lower edge, with a bar for the "share" that is done.
function Prompt.box(fonts, text, color, share, above)
    local w, h = window.size()
    local width = math.min(w - 24, math.max(share and 300 or 0, fonts.bold:width(text, 15, 0) + 36))
    local x, y = (w - width)/2, h - 112 - (above or 0)
    overlay.rect(x, y, width, 38, 10, 0xee142127)
    if share then overlay.rect(x + 12, y + 31, math.max(3, (width - 24) * share), 3, 1, 0x91e2c6) end
    Panel.label(fonts.bold, text, w/2, y + (share and 16 or 19), 15, color, width - 16, "center")
    return true
end

function Prompt.draw(view, fonts)
    local me, inbox = view.me, view.inbox
    if not me or not me.state or not inbox or inbox.paused then return end
    local now, aid, note = clock.now(), inbox.aid, inbox.aidNote
    if aid and aid.patient then return Prompt.box(fonts, aid.measure.felt, 0xf3f2eb) end
    if aid then
        local stop = (Gamepad.used() and "B" or "F") .. "   ·   Abbrechen"
        local share = math.min(1, (now - aid.from) / aid.measure.seconds)
        return Prompt.box(fonts, aid.measure.doing .. "          " .. stop, 0xf3f2eb, share)
    end
    if note and note.untilTime > now then return Prompt.box(fonts, note.text, 0xffdc92) end
    inbox.aidNote = nil
    local seated = me.state.car ~= nil
    if seated and view.world and Reach.find(view.world, me, view.players or {}) or Handle.at(view) == "aid" then
        local button = Gamepad.used() and (seated and "X" or "B") or seated and "E" or "F"
        return Prompt.box(fonts, button .. "   ·   Erste Hilfe", 0xffc16a)
    end
    local litter, full = stretcher(view)
    if full then return Prompt.box(fonts, litter .. "   ·   Hände voll", 0xffc16a) end
    if litter then return Prompt.box(fonts, (Gamepad.used() and "X" or "E") .. "   ·   " .. litter, 0xffc16a) end
end

local function minutes(seconds)
    seconds = math.max(0, math.ceil(seconds - 1e-6))
    return ("%d:%02d min"):format(math.floor(seconds / 60), seconds % 60)
end

-- What somebody unconscious reads. With the clinic on duty there is a choice after a while.
function Prompt.asleep(inbox, now)
    local left = minutes(inbox.paused - now)
    if inbox.aid and inbox.aid.patient then return "Bewusstlos · Jemand hilft dir" end
    if inbox.doomed then return "Bewusstlos · Ohne Hilfe stirbt deine Figur in " .. left end
    if not inbox.rise then return "Bewusstlos · Du wachst automatisch auf · " .. left end
    if inbox.rise > now then return "Bewusstlos · Die Klinik ist im Dienst · Aufstehen in " .. minutes(inbox.rise - now) end
    return ("Bewusstlos · %s   Selbst aufstehen · Sonst noch %s"):format(Gamepad.used() and "A" or "E", left)
end

-- The only key that works while unconscious. The pad sends Enter for its lowest button.
function Prompt.revive(inbox, dispatch)
    local ready = inbox.rise and inbox.rise <= clock.now()
    if ready and (input.pressed(string.byte("E")) or input.pressed(key.enter)) then dispatch("app aid rise") end
end

return Prompt
