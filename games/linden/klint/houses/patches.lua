local M = require("games.linden.scenery.materials")
local Drain = require("games.linden.klint.houses.drain")
local mend = require("games.linden.klint.wear.masonry")
local runoff = require("games.linden.klint.wear.runoff")
local masonry = {M.salt+0x644438,M.brick+0x704739,M.concrete+0x716964,M.plaster+0x8e816b}
local sheets = {M.wear+0x9d8b63,M.wear+0xbdb6a0,M.wear+0x945039,M.wear+0x536568}
local steel = M.iron+0x363b3e

-- Small repairs, service risers and torn bills live on the blind ends of industrial blocks, unless a shop front or a
-- gate covers the wall there.
return function(k,b,count,rough,covered)
    if k.detail > 1 or b.store or b.style=="luxury" or b.style=="finance" then return end
    local seed = b.seed
    local side = seed%2==0 and 1 or -1
    local x,z = side*(b.w/2-2.15),b.d/2
    if b.shop and math.abs(x)<8.7 then return end
    local width = 2.45
    local finish = masonry[seed%4+1]
    if k.detail>0 then
        if not covered then k:box(x,0.65,z,width,0.93,0.074,finish) end
        Drain.outlet(k,b)
        return
    end
    -- The stone backing is recessed by 8 cm. Keep the patch below the sill and off rolling doors.
    if rough and count>0 and (seed+count+side)%7==0 then return end
    if not b.shop then runoff(k,Drain.position(b),0,z-0.075,seed,M.concrete) end
    if covered then return end
    k:box(x,0.445,z-0.044,width,0.52,0.162,finish)
    if seed%3~=1 then mend(k,x-side*0.43,0.32,z+0.041,seed,3,finish) end
    if seed%3==0 and count==0 then
        k:box(x,1.51,z+0.005,0.43,0.7,0.26,steel)
        k:panel(x,1.58,z+0.14,0.336,0.31,M.iron+0x786952)
        for i=1,3 do k:panel(x,1.18+i*0.054,z+0.14,0.25,0.021,0x1e2221) end
    elseif seed%3==1 then
        for i=-1,1 do
            local u = x+i*0.41
            local h = 0.24+(seed+i)%5*0.035
            local depth = z+0.046+0.004*i
            k:panel(u,0.46,depth,0.43,h,sheets[(seed+i)%4+1])
            k:panel(u,0.46+h*0.27,depth+0.004,0.32,0.05,steel)
            k:panel(u-0.04,0.40,depth+0.005,0.19,0.073,sheets[(seed+i+1)%4+1])
        end
    end
end
