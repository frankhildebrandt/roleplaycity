local Access = require("games.linden.partners.access")
local symbols = require("games.linden.symbols")
local State = {period = 64^3}
local floor = math.floor
local actions = {"shake", "hug", "dance", "water", "apple", "bread", "pastry", "coffee", "stew", "beer", "spirit", "parcel"}
for index, action in ipairs(actions) do actions[action] = index end

-- A second colon selects the paired pose inside the existing ten-byte posture suffix.
-- Leave the ordinary posture free to take over immediately on a fall, boarding or device use.
function State.encode(state)
    local p = state.partner
    if not p or not Access.free(state) then return end
    local slot, tick = p.peer-1, p.start % State.period
    local flags = floor(slot/64) + (p.lead and 2 or 0) + (p.passed and 4 or 0)
    return "::" .. symbols[(state.walk or 1)-1] .. symbols[state.duty or 0] .. symbols[actions[p.action]]
        .. symbols[flags] .. symbols[slot%64] .. symbols[floor(tick/4096)] .. symbols[floor(tick/64)%64] .. symbols[tick%64]
end

function State.read(state, data)
    if not Access.free(state) then return end
    local n = {}
    for i = 2, 9 do
        n[i] = symbols.index[data:byte(i)]
        if not n[i] then return end
    end
    local action, flags = actions[n[4]], n[5]
    if not action or n[2] >= 6 or n[3] > 10 or flags > 7 or flags >= 4 and n[4] <= 3 then return end
    state.walk, state.duty = n[2]+1, n[3] > 0 and n[3] or nil
    state.partner = {
        peer = 1 + n[6] + 64*(flags%2), action = action, lead = flags%4 >= 2, passed = flags >= 4,
        start = n[7]*4096 + n[8]*64 + n[9],
    }
    return state
end

return State
