local quad = require("games.linden.vehicles.surfaces").quad

-- Seven stamped segments, clockwise from the top, then the middle bar.
local digits = {[0] = "123456", "23", "12457", "12347", "2367", "13467", "134567", "123", "1234567", "123467"}
local bars = {
    {0, 0.034}, {0.022, 0.017}, {0.022, -0.017}, {0, -0.034},
    {-0.022, -0.017}, {-0.022, 0.017}, {0, 0},
}

local function glyph(g, side, offset, strokes)
    local z = side*2.027
    for i = 1, #strokes do
        local bar = bars[tonumber(strokes:sub(i, i))]
        local x, y = offset + bar[1], 0.356 + bar[2]
        local w, h = 0.006, 0.022
        if bar[1] == 0 then w, h = 0.028, 0.006 end
        local left, right = side*(x-w), side*(x+w)
        quad(g, {left,y-h,z}, {right,y-h,z}, {right,y+h,z}, {left,y+h,z}, 0x14252a)
    end
end

-- Both plates read LH and the stable fleet number, independently of paint or driver.
return function(g, id)
    for side = -1, 1, 2 do
        glyph(g, side, -0.137, "456")
        glyph(g, side, -0.062, "23567")
        glyph(g, side, 0.023, "7")
        glyph(g, side, 0.104, digits[math.floor(id/10)])
        glyph(g, side, 0.183, digits[id%10])
    end
end
