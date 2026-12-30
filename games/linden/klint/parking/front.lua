local M = require("games.linden.scenery.materials")
local Decks = require("games.linden.klint.parking.decks")
local steel,white = M.iron+0x293d41,0x18ffe9bb
local yellow = M.iron+0xf2b644

-- Warm terracotta screens at the station and recessed bronze fins at Crown Point.
local function fins(k,p)
    local metal = p.floors==3 and M.iron+0x994c38 or M.iron+0xad9060
    local h = p.floors*Decks.pitch-0.43
    for s=-1,1,2 do
        for i=0,5 do
            local x = s*(12.24+i*0.61)
            k:box(x,h/2+0.18,16.14,0.12,h,0.52,metal,28*s)
        end
        for i=1,p.floors-1 do
            local y = i*Decks.pitch
            k:box(s*8.92,y+1.68,15.92,5.1,0.079,0.086,steel)
            k:box(s*8.92,y+2.17,15.92,5.1,0.079,0.086,steel)
        end
    end
    k:box(0,h+0.42,15.94,34.34,0.22,1.14,steel)
end

local function portal(k)
    for s=-1,1,2 do
        local x = s*3.65
        k:box(x,1.28,15.86,0.31,2.56,0.36,steel)
        for i=0,3 do k:box(x,0.31+i*0.42,16.05,0.316,0.21,0.032,yellow) end
        k:box(x,2.29,16.06,0.22,0.15,0.036,white)
        k:box(x,0.63,10.96,0.31,0.54,0.14,yellow)
        k:box(x,0.63,10.96,0.32,0.19,0.15,steel)
    end
    k:box(0,2.59,16.52,8.48,0.17,0.97,steel)
    k:box(0,2.491,16.86,8.18,0.04,0.14,white)
    k:box(0,0.006,15.25,6.83,0.012,0.29,steel)
    for i=-17,17 do k:box(i*0.19,0.016,15.25,0.078,0.01,0.26,0x111d1d) end
end

return function(k,p)
    fins(k,p)
    if k.detail<2 then portal(k) end
end
