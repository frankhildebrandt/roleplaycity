local Paint = require("games.linden.scenery.traces.paint")
local Brand = {
    ink = 0x102e39, deep = 0x174756, teal = 0x037879, ice = 0xdbece1,
    metal = 0x71898a, black = 0x142127, wood = 0x2aae7449,
    fuel = 0xff9c32, electric = 0x34e1cb, service = 0xf07655,
    warm = 0x01ffb24c, glow = 0x0153ebd8, pearl = 0x01fff3d4,
}

-- A glint cut into two opposing headlands. Both mast faces use the same handed mark.
function Brand.spark(k, x, y, z, size, color)
    local w, h = size*0.36, size*0.5
    k:tri(x+w,y+h,z, x-w,y-0.09*h,z, x,y-0.09*h,z, color)
    k:tri(x-w*0.83,y-h,z, x+w,y+0.12*h,z, x-w*0.11,y+0.12*h,z, color)
end

function Brand.mark(k, x, y, z, size)
    local w, h = size*0.86, size*0.47
    k:tri(x-w,y+h*0.68,z, x-w*0.61,y-h*0.62,z, x-w*0.18,y-h*0.62,z, Brand.glow)
    k:tri(x-w,y+h*0.68,z, x-w*0.18,y-h*0.62,z, x-w*0.5,y+h*0.32,z, Brand.glow)
    k:tri(x+w,y+h*0.68,z, x+w*0.51,y+h*0.32,z, x-w*0.07,y-h,z, Brand.glow)
    k:tri(x+w,y+h*0.68,z, x-w*0.07,y-h,z, x+w*0.54,y-h*0.7,z, Brand.glow)
    Brand.spark(k, x, y+0.058*size, z+0.012, size, Brand.warm)
end

local numbers = {"abcdef", "bc", "abdeg", "abcdg", "bcfg", "acdfg", "acdefg", "abc", "abcdefg", "abcdfg"}
local segments = {
    a = {0, 0.45}, b = {0.24, 0.225, true}, c = {0.24, -0.225, true}, d = {0, -0.45},
    e = {-0.24, -0.225, true}, f = {-0.24, 0.225, true}, g = {0, 0},
}

-- Lit segments remain legible on the approach, beyond the range of the font pass.
function Brand.digits(k, value, x, y, z, h, color)
    local text = tostring(value)
    for i = 1, #text do
        local glyph = numbers[tonumber(text:sub(i, i))+1]
        local mid = x + (i-(#text+1)/2)*h*0.75
        for j = 1, #glyph do
            local seg = segments[glyph:sub(j, j)]
            local w, d = seg[3] and 0.104 or 0.37, seg[3] and 0.343 or 0.104
            Paint.face(k, mid+seg[1]*h, y+seg[2]*h, z, w*h, d*h, color)
        end
    end
end

return Brand
