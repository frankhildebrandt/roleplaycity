local Game = require("games.linden")
local Protocol = require("engine.protocol")
local Look = require("games.linden.character.look")
local p = Game.spawn(1, "Mira")
local state = p.state
local encode, decode = Game.state.encode, Game.state.decode
local all = Look.neutral()
for key, value in pairs(Look.limits) do all[key] = value end
state.look = Look.encode(all)
local plain = "008" .. state.look
assert(encode(state) == plain and decode(plain).look == state.look)
state.walk, state.duty = 6, 10
local ordinary = encode(state)

-- The water pose shares a symbol with the active effect so entering water cannot clear the picture.
local effects = require("games.linden.influence.catalog")
assert(#effects <= 7)
for effect = 1, #effects do
    for step = 1, 6 do
        state.influence, state.walk = effect, step
        for i = 0, 3 do
            state.depth = i%2 == 1 and 2 or nil
            state.tank = i >= 2 and 0.76 or nil
            local wire = encode(state)
            local copy = assert(decode(wire))
            assert(copy.influence == effect and copy.duty == 10 and copy.walk == step)
            assert(copy.depth == state.depth and copy.tank == state.tank and copy.look == state.look)
            assert(#wire <= Protocol.stateLimit and encode(copy) == wire)
        end
    end
end
state.influence, state.depth, state.tank = nil, nil, nil

for i = 0, 101 do
    state.air = math.min(i, 100)/100
    state.tank = i < 101 and (100-i)/100 or nil
    for direction = -1, 1 do
        state.depth, state.stroke = i*0.1, direction ~= 0 and direction or nil
        local wire = encode(state)
        local copy = assert(decode(wire))
        assert(copy.stroke == state.stroke and copy.walk == 6 and copy.duty == 10 and copy.look == state.look)
        assert(math.abs(copy.depth-state.depth) < 0.006 and copy.tank == state.tank and copy.air == state.air)
        assert(encode(copy) == wire and #wire == #plain+8 and #wire <= Protocol.stateLimit)
    end
    state.depth, state.stroke = nil, nil
    state.lift = 1.22
    local wire = encode(state)
    local copy = assert(decode(wire))
    assert(copy.tank == state.tank and (copy.air or 1) == state.air and copy.lift == state.lift)
    assert(#wire <= Protocol.stateLimit)
    state.lift = nil
end
state.tank, state.air = 0.0999, 0.2501
local borderline = decode(encode(state))
assert(borderline.tank == 0.09 and borderline.air == 0.26)
state.tank, state.air = nil, nil
assert(encode(state) == ordinary)
for _, suffix in ipairs({":___", ":________", ":0000000", ":ZZZ__10", ":ZZZ0000", ":ZZZ001_", ":ZZ!0010"}) do
    assert(not decode(plain .. suffix))
end
state.depth = 2
local water = encode(state):sub(-8)
assert(not decode(ordinary .. water))
local symbols = require("games.linden.symbols")
local function pose(n)
    return decode(plain .. water:sub(1, -3) .. symbols[n] .. water:sub(-1))
end
assert(not pose(7) and not pose(8))
if #effects < 7 then assert(not pose((#effects+1)*8+1)) end
for key, value in pairs({floor = 1, wave = 1, sitting = true, depth = 22}) do
    local before = state[key]
    state[key] = value
    assert(not decode(encode(state)))
    state[key] = before
end
