local Game = require("games.linden")
local KCPD = require("games.linden.duty.kcpd")
local Save = require("games.linden.character.save")
local Protocol = require("engine.protocol")
local Inbox = require("games.linden.social.inbox")
local Exchange = require("games.linden.social.exchange")

-- Both land and water must preserve the complete kit in the existing one-symbol rank slot.
local function replicate(state, rank, vest)
    for _, wet in ipairs({false, true}) do
        local floor = state.floor
        if wet then state.floor, state.depth = 0, 1 end
        local wire = Game.state.encode(state)
        local remote = assert(Game.state.decode(wire))
        assert(remote.duty == rank and remote.vest == vest and remote.look == state.look)
        assert(#wire <= Protocol.stateLimit and Game.state.encode(remote) == wire)
        state.floor, state.depth = floor, nil
    end
end

return function(sim, actor, roster)
    local state, outfit, ownership = actor.state, actor.state.look, actor.closet
    local inbox = Inbox.new()
    local exchange = Exchange.new(sim, function(id, message)
        assert(id == actor.id)
        inbox:receive(message)
    end)
    local function employ(line)
        roster(line)
        exchange.jobs:tell(actor)
    end
    local function change(action)
        local ok = Game.action(sim.world, actor, sim.players, action)
        exchange:result(actor, action, ok)
        assert(state.look == outfit and actor.closet == ownership)
        return ok
    end
    for _, code in ipairs({16, 22, 27, 32, 42, 48, 54, 63}) do assert(not KCPD.read({}, code)) end
    roster("Nora:0 klinik 3")
    actor.x, actor.z, state.floor = 620, 12008.5, 1
    assert(not change("duty") and not change("vest"))
    for rank = 1, 5 do
        employ("Nora:0 polizei " .. rank)
        assert(not change("vest") and change("duty") and state.duty == rank and KCPD.kit(actor) == 0)
        assert(inbox.alert.title == "Polizei · " .. sim.world.jobs.ranks[rank].title)
        for i, label in ipairs(KCPD.vests) do
            assert(change("vest") and state.vest == i and state.duty == rank)
            assert(inbox.alert.detail:find(label, 1, true))
            replicate(state, rank, i)
        end
        assert(change("vest") and not state.vest and state.duty == rank)
        assert(change("duty") and not state.duty)
    end
    for _, point in ipairs({{620, 12008.5, 0}, {626, 12008.5, 1}, {637, 12008.5, 1},
                           {620, 12005, 1}, {620, 12012, 1}, {620, 12008.5, 2}}) do
        actor.x, actor.z, state.floor = unpack(point)
        assert(not change("duty") and not change("vest"))
    end
    actor.x, actor.z, state.floor = 114.65, 13060.65, 0
    assert(change("duty") and change("vest") and change("vest"))
    state.carry = 1
    assert(not change("vest") and state.vest == 2)
    state.carry = nil
    actor.x, actor.z = 629, 11984
    assert(not change("vest") and state.vest == 2)
    local data = assert(Save.encode(actor))
    local returned = Game.spawn(2, "Nora")
    assert(Save.restore(sim.world, returned, {}, data, Game.radius))
    assert(returned.state.duty == 5 and returned.state.vest == 2 and returned.state.look == outfit)
    actor.x, actor.z, state.floor = 139, -66, 1
    assert(not KCPD.kit(actor) and not change("vest"))
    assert(change("duty") and not state.duty and not state.vest)
    actor.x, actor.z, state.floor = 620, 12008.5, 1
    assert(change("duty") and change("vest"))
    roster("Nora:0 polizei 2")
    assert(state.duty == 2 and state.vest == 1)
    roster("Nora:0 klinik 3")
    assert(not state.duty and not state.vest and not change("vest"))
end
