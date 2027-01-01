local KCPD = require("games.linden.duty.kcpd")
local symbols = require("games.linden.symbols")
local Influence = require("games.linden.influence.catalog")
local floor = math.floor
local Codec = {}

local function pair(n)
    return symbols[floor(n/64)] .. symbols[n%64]
end

-- Round donor air down and the recipient's breath up. Neither HUD can offer help a tick too early.
local function percent(n, bottle)
    if n == 0 then return 0 end
    local value = bottle and floor(n*100 + 1e-8) or math.ceil(n*100 - 1e-8)
    return math.max(1, value)
end

-- The way of walking and the effect share one symbol. An unknown one must not pass for another pair.
local walks = 6
assert(walks*(#Influence + 1) <= 64)

local function pose(state)
    local walk, effect = state.walk or 1, state.influence or 0
    assert(walk >= 1 and walk <= walks and effect <= #Influence, "Unknown pose")
    return symbols[walk - 1 + walks*effect]
end

-- Two percentage gauges, a missing bottle and three vertical stroke states fit in three symbols.
-- A swimmer replaces the ordinary pose. Dry gear and recovering breath can accompany any pose.
function Codec.encode(state)
    if not (state.depth or state.tank or state.air) then return "" end
    local tank = state.tank and percent(state.tank, true) or 101
    local air = percent(state.air or 1)
    local value = ((state.stroke or 0) + 1)*128*128 + tank*128 + air
    local meters = ":" .. symbols[floor(value/4096)] .. pair(value%4096)
    if not state.depth then return meters end
    return meters .. pair(floor(state.depth*100 + 0.5)) .. pose(state) .. symbols[KCPD.pack(state)]
end

-- Consume a water suffix before decoding the optional land posture.
function Codec.read(state, data)
    local wet = data:byte(-8) == 58
    if not wet and data:byte(-4) ~= 58 then return data end
    local count, n = wet and 7 or 3, {}
    for i = 1, count do
        n[i] = symbols.index[data:byte(i-count-1)]
        if not n[i] then return end
    end
    local value = n[1]*4096 + n[2]*64 + n[3]
    local stroke, tank, air = floor(value/16384) - 1, floor(value/128)%128, value%128
    if air > 100 or tank > 101 or stroke > 1 then return end
    if tank <= 100 then state.tank = tank/100 end
    if air < 100 then state.air = air/100 end
    if wet then
        local depth = (n[4]*64 + n[5])/100
        if state.floor ~= 0 or state.sitting or state.wave ~= 0 or depth > 12 then return end
        local walk, effect = n[6]%walks + 1, floor(n[6]/walks)
        if not KCPD.read(state, n[7]) then return end
        if effect > 0 and not Influence[effect] then return end
        state.depth, state.walk, state.air = depth, walk, air/100
        if effect > 0 then state.influence = effect end
        if stroke ~= 0 then state.stroke = stroke end
    elseif stroke ~= 0 then
        return
    end
    return data:sub(1, -count-2)
end

return Codec
