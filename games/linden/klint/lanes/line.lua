local M = require("games.linden.scenery.materials")
-- A line narrower than a pixel breaks up into dashes. These strips reach past the paint on either side and count the way
-- across in blue, so shaders/road_paint.glsl can draw the line itself. Red names the paint, green the road below.
local Line = {white={code=0x000000,plain=M.chalk+0xbfb9a6}, yellow={code=0x100000,plain=M.chalk+0xbf913b}}
local under = {avenue=0x0000,bridge=0x0800,street=0x1000,highway=0x2000}
local reach = 0.512
Line.rim = 0.2

local function count(from,width)
    return math.floor(255*(0.5+from/width)+0.5)
end

-- Colours for both halves of a strip whose long edges lie this far to either side of the line. The first triangle has
-- its corners on the low, high and high edge, the second on the low, high and low one.
function Line.tints(k,paint,road,low,high)
    if not (k.g and k.g.vertexColors) then return paint.plain,paint.plain end
    local base = M.chalk+paint.code+under[road]
    local l,h = base+count(low,reach),base+count(high,reach)
    return k.g:vertexColors(l,h,h),k.g:vertexColors(l,h,l)
end

-- Cover the strip from a to b along X. The line runs along z.
function Line.draw(k,a,b,y,z,paint,road,low,high)
    local one,two = Line.tints(k,paint,road,low,high)
    k:tri(a,y,z+low, a,y,z+high, b,y,z+high, one)
    k:tri(a,y,z+low, b,y,z+high, b,y,z+low, two)
end

return Line
