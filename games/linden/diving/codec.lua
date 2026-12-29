local symbols = require("games.linden.symbols")
local floor = math.floor
local Codec = {}

local function pair(n)
    return symbols[floor(n/64)] .. symbols[n%64]
end

local function percent(n)
    return n > 0 and math.max(1, math.ceil(n*100 - 1e-8)) or 0
end

-- Two percentage gauges, a missing bottle and three vertical stroke states fit in three symbols.
-- A swimmer replaces the ordinary pose. Dry gear and recovering breath can accompany any pose.
function Codec.encode(state)
    if not (state.depth or state.tank or state.air) then return "" end
    local tank = state.tank and percent(state.tank) or 101
    local air = percent(state.air or 1)
    local value = ((state.stroke or 0) + 1)*128*128 + tank*128 + air
    local meters = ":" .. symbols[floor(value/4096)] .. pair(value%4096)
    if not state.depth then return meters end
    return meters .. pair(floor(state.depth*100 + 0.5)) .. symbols[state.walk or 1] .. symbols[state.duty or 0]
end

-- Consume a water suffix before decoding the optional nine-symbol land posture.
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
        if n[6] < 1 or n[6] > 6 or n[7] > 10 then return end
        state.depth, state.walk, state.air = depth, n[6], air/100
        if stroke ~= 0 then state.stroke = stroke end
        if n[7] > 0 then state.duty = n[7] end
    elseif stroke ~= 0 then
        return
    end
    return data:sub(1, -count-2)
end

return Codec
