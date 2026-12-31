local M = require("games.linden.scenery.materials")
local mend = require("games.linden.klint.wear.masonry")
local runoff = require("games.linden.klint.wear.runoff")
local masonry = {M.salt+0x644438,M.brick+0x704739,M.concrete+0x716964,M.plaster+0x8e816b}
local sheets = {M.wear+0x9d8b63,M.wear+0xbdb6a0,M.wear+0x945039,M.wear+0x536568}
local steel = M.iron+0x363b3e

-- A rolling door sometimes replaces the last window in street.lua.
local function exposed(b,side)
    if b.shop then return false end
    if b.style~="tenement" and b.style~="estate" then return true end
    local count = math.floor((b.w/2-2-0.32)/2.63)
    return count==0 or (b.seed+count+side)%7~=0
end

-- Small repairs, service risers and torn bills live on the blind ends of industrial blocks.
return function(k,b)
    if k.detail > 1 or b.store or b.style=="luxury" or b.style=="finance" then return end
    local seed = b.seed
    local side = seed%2==0 and 1 or -1
    local x,z = side*(b.w/2-2.15),b.d/2
    if b.shop and math.abs(x)<8.7 then return end
    local width = 2.45
    local finish = masonry[seed%4+1]
    k:box(x,0.65,z,width,0.93,0.074,finish)
    local pipe = side*(b.w/2-0.8)
    k:tube(pipe,0.12,z+0.094,pipe,3.98,z+0.094,0.066,0.066,6,steel)
    if k.detail > 0 then return end
    local clear = exposed(b,side)
    -- The pipe stands just beyond the patch. The stone backing is recessed by 8 cm.
    if clear then runoff(k,pipe,0,z-0.075,seed,M.concrete) end
    if seed%3~=1 then mend(k,x-side*0.43,0.32,z+0.041,seed,3,clear and finish) end
    for i=0,3 do
        k:box(pipe,0.31+i*1.14,z+0.096,0.19,0.075,0.176,M.iron+0x665549)
    end
    if seed%3==0 then
        k:box(pipe-side*0.32,1.51,z+0.105,0.43,0.7,0.26,steel)
        k:panel(pipe-side*0.32,1.58,z+0.25,0.336,0.31,M.iron+0x786952)
        for i=1,3 do k:panel(pipe-side*0.32,1.18+i*0.054,z+0.25,0.25,0.021,0x1e2221) end
    elseif seed%3==1 then
        for i=-1,1 do
            local u = x+i*0.41
            local h = 0.29+(seed+i)%5*0.066
            local depth = z+0.059+0.008*i
            k:panel(u,0.72,depth,0.43,h,sheets[(seed+i)%4+1])
            k:panel(u,0.72+h*0.27,depth+0.004,0.32,0.05,steel)
            k:panel(u-0.04,0.66,depth+0.005,0.19,0.073,sheets[(seed+i+1)%4+1])
        end
    end
end
