local C = require("games.linden.scenery.traces.palette")
local face = require("games.linden.scenery.traces.paint").face
local colors = {0xd75c43, 0xf3b036, 0x287a8e, 0x95bd95}
local profile = {{0,0.12},{0.14,0.22},{0.65,0.285},{1.38,0.296},{1.94,0.228},{2.26,0.115},{2.39,0.014}}

-- Join the rails at a pointed nose, with a different stripe on each rental board.
local function board(k, tint, stretch)
    local y, w = 0, profile[1][2]
    for i = 2, #profile do
        local v, r = profile[i][1]*stretch, profile[i][2]
        for s = -1, 1, 2 do
            local z = s*0.042
            k:tri(-s*w,y,z, s*w,y,z, s*r,v,z,tint)
            k:tri(-s*w,y,z, s*r,v,z, -s*r,v,z,tint)
            k:tri(s*w,y,z, s*w,y,-z, s*r,v,-z,C.cream)
            k:tri(s*w,y,z, s*r,v,-z, s*r,v,z,C.cream)
        end
        y,w = v,r
    end
    if k.detail > 1 then return end
    face(k,0,y*0.68,0.049, 0.486,0.121,C.cream,-21)
    face(k,0,y*0.60,0.049, 0.496,0.043,C.cream,-21)
    face(k,0,y*0.37,0.049, 0.036,y*0.68,C.cream)
    if k.detail == 0 then
        face(k,0,y*0.233,0.054, 0.326,0.583,C.navy)
        for i = -1, 1 do face(k,0.082*i,y*0.233,0.057, 0.018,0.49,C.blue) end
        face(k,0,y*0.843,0.053, 0.172,0.172,C.cream,45)
    end
end

return function(k)
    k:box(0,0.12,0, 3.27,0.26,0.66,C.wood)
    k:box(0,1.14,-0.133, 3.23,0.16,0.151,C.oak)
    for s = -1, 1, 2 do k:box(s*1.548,0.7,-0.193, 0.132,1.4,0.139,C.oak) end
    for i, tint in ipairs(colors) do
        board(k:at((i-2.5)*0.756,0.25,0),tint,0.94+i%3*0.092)
    end
    if k.detail < 2 then k:box(0,0.179,0.338, 3.151,0.062,0.029,0x18ffd790) end
    if k.detail == 0 then
        for i = -2, 2 do k:box(i*0.756,1.151,0.072, 0.065,0.088,0.385,C.pine) end
    end
end
