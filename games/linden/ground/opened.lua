local Codec = require("games.linden.economy.codec")
-- The bag on the ground that stands open next to the own things, as its owner's messages describe it.
local Opened = {}

-- Put the content into a state. A dash means that no bag is open.
function Opened.read(state, text)
    state.ground, state.groundRevision = nil, nil
    if text == "-" then return true end
    local revision, code = text:match("^(%d+)%.(%S+)$")
    local bag = code and Codec.decode(code)
    if not bag or not bag.slots then return false end
    state.ground, state.groundRevision = bag, tonumber(revision)
    return true
end

-- Somebody else has reached into the bag. Everything else on the screen stays valid.
function Opened.receive(inbox, text)
    local economy = inbox.economy
    if not economy or not economy.state then return end
    Opened.read(economy.state, text)
    economy.at = clock.now()
end

-- The revisions a request has to name, so nobody takes what is no longer there.
function Opened.revision(state)
    return state.groundRevision and state.revision .. "." .. state.groundRevision or tostring(state.revision)
end

return Opened
