local Materials = require("games.linden.scenery.materials")
local collar = Materials.iron + 0x686b61
local rim = Materials.iron + 0x918c77
local throat = Materials.iron + 0x1d2829

-- Join two rectangular sections. Signed half-widths turn the casting with the pipe.
local function band(k, x, y, z, w, h, t, u, v, color)
    for s = -1, 1, 2 do
        local a, b = x-s*w, x+s*w
        local c, d = x-s*u, x+s*u
        local low, high = y-s*h, y-s*v
        k:tri(a,low,z, b,low,z, d,high,t, color)
        k:tri(a,low,z, d,high,t, c,high,t, color)
        k:tri(b,low,z, b,y+s*h,z, d,y+s*v,t, color)
        k:tri(b,low,z, d,y+s*v,t, d,high,t, color)
    end
end

-- The rain leaves the pipe 5 cm out. Behind a shop pier it has already dropped
-- by the time it clears the stone, so the opening becomes a low horizontal slot.
return function(k, pipe, throughPost)
    local x, z, s = unpack(pipe)
    local y, h = 0.17, 0.055
    local front, inside = z+s*0.054, z+s*0.0475
    if throughPost then
        y, h = 0.139, 0.027
        front, inside = z+s*0.131, z+s*0.123
    end
    local back, w = front-s*0.114, s*0.05
    band(k, x, y, back, w, h, front, w, h, collar)
    band(k, x, y, front, w, h, inside, s*0.039, h-0.01, rim)
    k:panel(x, y, inside, 0.078, 2*h-0.02, throat)
    if not throughPost then
        k:tri(x-w,y-h,back, x-w,y+h,back, x+w,y+h,back, collar)
        k:tri(x-w,y-h,back, x+w,y+h,back, x+w,y-h,back, collar)
    end
end
