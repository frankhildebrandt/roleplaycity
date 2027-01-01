-- Cuffs and the ankle monitor survive the trip over the network together with everything that shares their place.
local State = require("games.linden.state")
local Identity = require("games.linden.character.identity")
local look = Identity.initial("Mira")
local function trip(extra)
    local state = {floor = 0, mode = 2, wave = 0, sitting = false, look = look}
    for key, value in pairs(extra) do state[key] = value end
    local copy = assert(State.decode(State.encode(state)), State.encode(state))
    for _, key in ipairs({"cuffs", "monitor", "legPose", "weapon", "influence", "car", "seat"}) do
        assert(copy[key] == state[key], key)
    end
    assert(State.encode(copy) == State.encode(state))
    return State.encode(state)
end

for cuffs = 0, 2 do
    for monitor = 0, 2 do
        local bonds = {cuffs = cuffs > 0 and cuffs or nil, monitor = monitor > 0 and monitor or nil}
        trip(bonds)
        for _, more in ipairs({{legPose = 2}, {influence = 1}, {sitting = true, car = 3, seat = 2}, {weapon = 4}}) do
            for key, value in pairs(bonds) do more[key] = value end
            trip(more)
        end
    end
end

-- Free people send exactly what they sent before.
assert(#trip({}) == 3 + #look)
local bound = trip({cuffs = 1})
assert(not State.decode(bound:sub(1, -2) .. "0") and not State.decode(bound:sub(1, -2) .. "9"))
