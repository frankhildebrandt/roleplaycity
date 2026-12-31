local M = require("games.linden.scenery.materials")
local C = require("games.linden.scenery.traces.palette")
local paints = {C.teal, C.red, C.blue, C.ochre, C.mint}
local hides = {0x5b3a28, 0x7a5236, 0x2b2927}

-- Every third bicycle has spent years outside. Its paint lost the gloss and rust breaks through.
return function(seed)
    local worn = seed%3 == 0
    local paint, bright = paints[seed%#paints+1], M.lacquer + 0xb4bab7
    return {
        paint = (worn and M.iron or M.lacquer) + paint,
        chrome = worn and M.iron + 0x9a9f9b or bright, alloy = bright,
        steel = M.iron + 0x575d5c, chain = M.iron + 0x4a443d, black = M.lacquer + 0x1d2223,
        rubber = 0x262a2a, tread = 0x3a3a36, wall = seed%2 == 0 and 0xa58a62 or 0x262a2a,
        leather = hides[math.floor(seed/3)%#hides+1], plastic = 0x222728,
        red = M.lacquer + 0xb0221b, amber = M.lacquer + 0xe0851c, lens = M.lacquer + 0xdfe5e2,
        coal = C.coal, wicker = C.rope, weave = 0x9c7a4b,
    }
end
