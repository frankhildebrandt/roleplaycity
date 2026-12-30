local Weapons = require("games.linden.combat.weapons")
local symbols = require("games.linden.symbols")
local Codec = {steepest = 0.75}
local floor, max, min = math.floor, math.max, math.min
local step = Codec.steepest / 31

-- The drawn weapon and how it is held take one symbol each. Zero is a lowered weapon, the rest is the slope of the aim.
function Codec.encode(state)
    if not state.weapon then return "" end
    local slope = state.aim and max(1, min(63, floor(state.aim / step + 32.5))) or 0
    return symbols[state.weapon] .. symbols[slope]
end

function Codec.read(state, weapon, slope)
    if not Weapons[weapon] or not slope then return false end
    state.weapon, state.aim = weapon, slope > 0 and (slope - 32) * step or nil
    return true
end

return Codec
