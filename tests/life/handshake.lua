local choices = require("games.linden.partners.choices")
local Handover = {}

local function bag(r, client)
    local previous = client.inbox.economy
    client:action("app econ view")
    r:wait("inventory", function() return client.inbox.economy ~= previous end)
    return client.inbox.economy.state.pocket
end

function Handover.verify(r, a, b)
    assert(not bag(r, a).water and bag(r, b).water == 2)
end

-- Pass a drink to a newly hired contact. Other people see the gesture but never receive its prompt.
function Handover.give(r, a, b, passerby)
    r:at(passerby, 0, 7)
    local start = r.sim.tick
    r:wait("nearby contacts", function() return a.tick > start and passerby.tick > start end)
    local target = assert(choices(a)[1])
    assert(target.id == b.id and target.name == "Jan Herbst" and not target.offer:find("Account_", 1, true))
    assert(bag(r, a).water == 1)
    a:action(target.offer .. "give pocket water " .. a.inbox.economy.state.revision)
    r:wait("hand offer", function() return b.inbox.partners.current end)
    local offer = b.inbox.partners.current
    assert(offer.name == "Nora Strand" and offer.incoming and not passerby.inbox.partners.current)
    b:action("app partners accept " .. offer.key)
    r:wait("handover", function()
        local state = passerby.players[a.id].state.partner
        return state and state.passed and b.inbox.partners.receipt == offer.key
    end)
    assert(not passerby.inbox.partners.receipt and not passerby.inbox.economy)
    r:wait("hands free", function() return not a.inbox.partners.current and not b.inbox.partners.current end)
    Handover.verify(r, a, b)
end

return Handover
