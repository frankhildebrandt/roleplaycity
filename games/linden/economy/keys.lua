local symbols = require("games.linden.symbols")
local Keys = {}
local floor = math.floor
local last = 0

-- Name a new bag. The names follow the wall clock, so a restarted server never gives one away twice.
function Keys.next()
    last = math.max(last + 1, floor(clock.unix()) * 1000)
    local key, rest = "", last
    while rest > 0 do
        key, rest = symbols[rest % 64] .. key, floor(rest / 64)
    end
    return key
end

return Keys
