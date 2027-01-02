-- What a robbery says on the screen while the menu is closed: how somebody gets out of it, and whom Z would offer.
local Choices = require("games.linden.robbery.choices")
local Gamepad = require("games.linden.gamepad")
local Handle = require("games.linden.handle")
local Raid = require("games.linden.robbery.inbox")
local Surrender = require("games.linden.robbery.surrender")
local Surroundings = require("games.linden.police.surroundings")
local Prompt = {}
local gap = "          "

-- For the person who is tied, raises the hands or was robbed a moment ago. At the wheel Z is the ignition.
function Prompt.own(view)
    local state, used = view.me.state, Gamepad.used()
    local stop = gap .. (used and "Kreuz unten" or "Z") .. "   ·   Stopp"
    if state.tie then
        local loose = Handle.at(view) == "loose" and gap .. (used and "B" or "F") .. "   ·   Fesseln lösen (30 s)" or ""
        return "Du bist gefesselt" .. loose .. stop
    end
    if Surrender.is(state) then
        return "Du ergibst dich" .. gap .. (used and "R3" or "X") .. "   ·   Hände runter" .. stop
    end
    if Raid.concerns(view.inbox, state) and not (state.car and (state.seat or 1) == 1) then return "Überfall" .. stop end
end

-- For everybody who could do something with somebody else here.
function Prompt.guidance(view)
    if not Surroundings.free(view) then return end
    local other = Choices.first(view, Surroundings.people(view))
    return other and "Z    ·    " .. Choices.sight(other.state)
end

return Prompt
