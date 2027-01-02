local Dance = require("games.linden.gestures.dance")
local symbols = require("games.linden.symbols")
-- The dance at the very end of a state: its gesture ID and the tempo in beats per minute, or 0 for the usual one. Both
-- have room up to 4095. A client without that dance still accepts the state.
local Codec = {slowest = 40, fastest = 300}
local mark = ":~"
assert(Dance.last < 4096)

local function pair(n)
    return symbols[math.floor(n / 64)] .. symbols[n % 64]
end

function Codec.encode(state)
    if state.wave <= 0 or not Dance.is(state.emote) then return "" end
    return mark .. pair(state.emote) .. pair(state.tempo or 0)
end

-- Cut the dance off the end of a state. Returns the rest, or nothing if it is broken.
function Codec.read(state, data)
    local rest, codes = data:match("^(.*)" .. mark .. "(.*)$")
    if not rest then return data end
    if #codes ~= 4 or state.wave <= 0 then return end
    local n = {}
    for i = 1, 4 do
        n[i] = symbols.index[codes:byte(i)]
        if not n[i] then return end
    end
    local id, tempo = n[1] * 64 + n[2], n[3] * 64 + n[4]
    if not Dance.is(id) or tempo > 0 and (tempo < Codec.slowest or tempo > Codec.fastest) then return end
    state.emote, state.tempo = id, tempo > 0 and tempo or nil
    return rest
end

return Codec
