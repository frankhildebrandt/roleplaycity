local Plan = require("games.linden.klint.plan")
local M = require("games.linden.scenery.materials")
local iron, band = M.iron+0x493932, M.iron+0x303331
local oxide, steel = M.iron+0x82482e, M.iron+0x81796a
local pile = {0.195,-0.69, 0.195,-0.962, 0.167,-0.99, -0.167,-0.99, -0.195,-0.962, -0.195,-0.69}
local collar = {0.24,-0.69, 0.24,-1.07, -0.24,-1.07, -0.24,-0.69}

-- Both profiles end inside the concrete. Only the buried pile can omit its bottom.
local function profile(k, x, outline, lo, hi, color, bottom)
    local anchor, back = x+outline[1], outline[2]
    for i = 1, #outline-2, 2 do
        local a,b = x+outline[i], outline[i+1]
        local u,v = x+outline[i+2], outline[i+3]
        k:tri(a,lo,b, u,lo,v, u,hi,v, color)
        k:tri(a,lo,b, u,hi,v, a,hi,b, color)
        if i > 1 then
            k:tri(anchor,hi,back, a,hi,b, u,hi,v, color)
            if bottom then k:tri(anchor,lo,back, u,lo,v, a,lo,b, color) end
        end
    end
end

-- Runoff starts under a collar. Cargo hulls rub higher than small craft.
local function wear(k, p, seed, sea)
    local x = (seed%3-1)*p.w/3+(seed%7-3)*0.024
    local z = -0.994
    k:tri(x-0.051,-0.68,z, x+0.02,-0.68,z, x-0.018,-1.06-seed%11*0.07,z, oxide)
    k:tri(x+0.04,-0.68,z, x+0.078,-0.68,z, x+0.06,-0.83-seed%5*0.06,z, oxide)
    local _,style = Plan.district(p.x,p.z)
    local height = (style=="mill" or style=="quay") and 1.82 or 1.18
    local y = sea+height+(seed%9-4)*0.035
    local u = ((seed+1)%3-1)*p.w/3
    local w, tilt = 0.123+seed%5*0.008, (seed%7-3)*0.011
    k:tri(u-w,y,z, u+w,y+tilt,z, u+0.065,y-0.051,z, steel)
    k:tri(u-0.11,y-0.09,z, u+w-0.02,y-0.09+tilt,z, u-0.06,y-0.12,z, steel)
end

return function(k, p, seed, sea)
    for i = -1,1 do
        local x = i*p.w/3
        if k.detail == 0 then
            profile(k,x,pile,-4.07,-0.04,iron,false)
            profile(k,x,collar,-0.68,-0.48,band,true)
        else
            k:box(x,-2.055,-0.81,0.39,4.03,0.36,iron)
            k:box(x,-0.58,-0.91,0.48,0.2,0.32,band)
        end
    end
    if k.detail == 0 then wear(k,p,seed,sea) end
end
