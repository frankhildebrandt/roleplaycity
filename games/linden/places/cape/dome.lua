local M = require("games.linden.scenery.materials")
local copper = M.palette(M.iron, {0x497e79, 0x568b83, 0x568980, 0x51857f})
local lining, rim = 0x243849, 0xceb17b
local radius, spring = 5.72, 4.26

-- Sweep two spherical shutters about the X axis, leaving a true opening for the refractor.
return function(k)
    local detail = k.detail+1
    local steps, bands = ({16, 12, 8, 8})[detail], ({6, 4, 3, 3})[detail]
    local slit = math.asin(0.97/radius)
    for s = -1, 1, 2 do
        local function arc(i, j)
            local a = slit + (math.pi/2-slit)*j/bands
            local b = (s == 1 and i or steps-i)*math.pi/steps
            local r = radius*math.cos(a)
            return s*radius*math.sin(a), spring+r*math.sin(b), r*math.cos(b)
        end
        for i = 1, steps do
            local x, y, z = arc(i-1, 0)
            local u, v, w = arc(i, 0)
            if k.detail < 2 then k:tube(x,y,z, u,v,w, 0.095,0.095,4,rim) end
            for j = 1, bands do
                local a, b, c = arc(i-1, j)
                local p, q, r = arc(i, j)
                local color = copper[1+(j+i%2)%#copper]
                k:tri(x,y,z, p,q,r, u,v,w, color)
                if j < bands then k:tri(x,y,z, a,b,c, p,q,r, color) end
                k:tri(x,y,z, u,v,w, p,q,r, lining)
                if j < bands then k:tri(x,y,z, p,q,r, a,b,c, lining) end
                if k.detail == 0 and i%4 == 0 then
                    k:tube(u,v,w, p,q,r, 0.043,0.043,3,0x366260)
                end
                x, y, z, u, v, w = a, b, c, p, q, r
            end
        end
    end
end
