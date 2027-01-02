local Goods = require("games.linden.economy.goods")
local symbols = require("games.linden.symbols")
-- What everybody sees of a handover, at the very end of a state: the role, the hand, whether the hands have met, whether it
-- is an open trade instead of something slipped, the other person and the thing. Zero stands for a neutral parcel, and only
-- what everybody saw before has its article number. Persons and articles have room up to 4095, the first symbol keeps a bit
-- for later.
local Codec = {roles = 2}
local mark = ":="

local function pair(n)
    return symbols[math.floor(n / 64)] .. symbols[n % 64]
end

function Codec.encode(state)
    if not state.pass then return "" end
    local flags = state.pass + (state.passLeft and 4 or 0) + (state.passed and 8 or 0) + (state.passOpen and 16 or 0)
    return mark .. symbols[flags] .. pair(state.passPeer) .. pair(state.passGood and Goods[state.passGood].index or 0)
end

-- Cut the handover off the end of a state. Returns the rest, or nothing if it is broken.
function Codec.read(state, data)
    local rest, codes = data:match("^(.*)" .. mark .. "(.*)$")
    if not rest then return data end
    if #codes ~= 5 then return end
    local n = {}
    for i = 1, 5 do
        n[i] = symbols.index[codes:byte(i)]
        if not n[i] then return end
    end
    local role, peer, good = n[1] % 4, n[2] * 64 + n[3], n[4] * 64 + n[5]
    if n[1] > 31 or role < 1 or role > Codec.roles or peer < 1 or good > 0 and not Goods[good] then return end
    state.pass, state.passLeft, state.passed = role, n[1] % 8 > 3 or nil, n[1] % 16 > 7 or nil
    state.passOpen, state.passPeer, state.passGood = n[1] > 15 or nil, peer, good > 0 and Goods[good].id or nil
    return rest
end

return Codec
