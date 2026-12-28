local bit = require("bit")
local Colour = {}

-- Match the renderer's linear light before choosing an ivory or ink outline.
function Colour.contrast(rgb)
    local r, g, b = math.floor(rgb/65536), math.floor(rgb/256)%256, rgb%256
    local light = 0.2126*(r/255)^2.2 + 0.7152*(g/255)^2.2 + 0.0722*(b/255)^2.2
    return light > 0.19 and 0x0b1720 or 0xfff9eb
end

-- Remove the low bits before averaging to keep carries out of adjacent channels.
function Colour.mid(a, b)
    return bit.rshift(bit.band(a,0xfefefe)+bit.band(b,0xfefefe), 1)
end

return Colour
