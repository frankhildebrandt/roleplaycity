local quad = require("games.linden.vehicles.surfaces").quad

-- Seven stamped segments, clockwise from the top, then the middle bar.
local digits = {[0] = "123456", "23", "12457", "12347", "2367", "13467", "134567", "123", "1234567", "123467"}
local bars = {
    {0, 0.034}, {0.022, 0.017}, {0.022, -0.017}, {0, -0.034},
    {-0.022, -0.017}, {-0.022, 0.017}, {0, 0},
}

local function glyph(g, side, offset, strokes, y0, z)
    for i = 1, #strokes do
        local bar = bars[tonumber(strokes:sub(i, i))]
        local x, y = offset + bar[1], y0 + bar[2]
        local w, h = 0.006, 0.022
        if bar[1] == 0 then w, h = 0.028, 0.006 end
        local left, right = side*(x-w), side*(x+w)
        quad(g, {left,y-h,z}, {right,y-h,z}, {right,y+h,z}, {left,y+h,z}, 0x14252a)
    end
end

-- Both plates read LH and the stable fleet number, independently of paint or driver.
return function(g, id, spec)
    for side = -1, 1, 2 do
        local y, z = 0.356, side*2.027
        if spec and spec.plateY then
            local panel = side < 0 and spec.frontZ or spec.rearZ
            y, z = spec.plateY, panel + side*0.005
            g:box(0,y,panel + side*0.002, 0.52,0.116,0.004,0xfff8de)
        end
        glyph(g, side, -0.137, "456", y, z)
        glyph(g, side, -0.062, "23567", y, z)
        glyph(g, side, 0.023, "7", y, z)
        -- Cars beyond the first hundred need a third digit, which moves the others closer together.
        local step = id > 99 and 0.064 or 0.079
        for place = id > 99 and 2 or 1, 0, -1 do
            glyph(g, side, (id > 99 and 0.215 or 0.183) - place*step, digits[math.floor(id/10^place)%10], y, z)
        end
    end
end
