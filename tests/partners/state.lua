local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Look = require("games.linden.character.look")
local Catalog = require("games.linden.partners.catalog")
local State = require("games.linden.partners.state")
local Goods = require("games.linden.economy.goods")
local state = Game.spawn(1, "A").state
local look = Look.neutral()
for _, key in ipairs(Look.fields) do look[key] = Look.limits[key] end
state.look, state.walk, state.duty = Look.encode(look), 6, 10
local before = Game.state.encode(state)

-- All poses share the same fixed budget, even with the longest appearance and maximum slot.
local function check(action, passed)
    for _, peer in ipairs({1, 64, 65, 128}) do
        for _, lead in ipairs({false, true}) do
            for _, tick in ipairs({0, 1, 63, 64, 4095, 4096, State.period-1, State.period+1}) do
                state.partner = {peer = peer, lead = lead, action = action, start = tick, passed = passed}
                local code = Game.state.encode(state)
                assert(#code == #before and #code <= Protocol.stateLimit)
                local value = assert(Game.state.decode(code))
                local p = assert(value.partner)
                assert(p.action == action and p.start == tick % State.period and p.peer == peer)
                assert(p.lead == lead and p.passed == passed and value.look == state.look)
                assert(value.walk == 6 and value.duty == 10 and not value.car and not value.lift)
                assert(Game.state.encode(value) == code)
            end
        end
    end
end
for _, action in ipairs(Catalog.gestures) do check(action, false) end
for _, good in ipairs(Goods) do
    check(Catalog.prop(good.id), true)
    check(Catalog.prop(good.id), false)
end
local prefix = before:sub(1, -11) .. "::"
for _, suffix in ipairs({"60100000", "0B100000", "00000000", "00_00000", "00140000", "00480000", "0010000!"}) do
    assert(not Game.state.decode(prefix .. suffix), suffix)
end
state.device = 2
local ordinary = assert(Game.state.decode(Game.state.encode(state)))
assert(ordinary.device == 2 and not ordinary.partner)
state.device, state.partner = nil, nil
assert(Game.state.encode(state) == before)
