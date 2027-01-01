local Goods = require("games.linden.economy.goods")
local kinds = require("games.linden.consume.kinds")
local symbols = require("games.linden.symbols")
-- What everybody sees of somebody who eats, drinks or smokes: the article, the hand and the full seconds so far.
-- Articles and seconds have room up to 4095, the symbol of the hand keeps five bits for later.
local Codec = {}

local function pair(n)
    return symbols[math.floor(n / 64)] .. symbols[n % 64]
end

function Codec.encode(state)
    if not state.consume then return "" end
    return ":::" .. pair(Goods[state.consume].index) .. symbols[state.consumeLeft and 1 or 0] .. pair(state.consumeAge)
end

-- Cut the meal off the end of a state. Returns the rest, or nothing if it is broken.
function Codec.read(state, data)
    local rest, codes = data:match("^(.*):::([%w_%-]+)$")
    if not rest then return data end
    if #codes ~= 5 then return end
    local n = {}
    for i = 1, 5 do n[i] = symbols.index[codes:byte(i)] end
    local good, age = Goods[n[1] * 64 + n[2]], n[4] * 64 + n[5]
    if not good or good.rank or n[3] > 1 or age > kinds(good.id).seconds then return end
    state.consume, state.consumeLeft, state.consumeAge = good.id, n[3] == 1 or nil, age
    return rest
end

return Codec
