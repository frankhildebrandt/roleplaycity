local M = require("games.linden.scenery.materials")
local Order = require("games.linden.klint.civic.order")
local Weather = require("games.linden.klint.civic.weather")
local shell,band = M.exterior(M.concrete)+0xd0cabb,M.exterior(M.concrete)+0xa29d90
local glass = M.glass+0x3c5056
local rust,dirt = M.exterior(M.concrete)+0x80563a,M.exterior(M.concrete)+0x5c574d
local pitch,valley,peak = 6,6.62,8.05

-- The folded concrete roof of the jet age reaches out over both fronts. Every valley drains over its edge onto the band
-- of concrete below. Local +Z points away from the hall, the frame lies in the middle of 24 m of wall.
return function(k,seed)
    for i=-2,1 do
        local x = i*pitch
        Order.rake(k,x,valley,x+pitch/2,peak,-0.5,2.1,0.24,shell)
        Order.rake(k,x+pitch/2,peak,x+pitch,valley,-0.5,2.1,0.24,shell)
        k:tri(x,valley-0.24,0.1,x+pitch,valley-0.24,0.1,x+pitch/2,peak-0.24,0.1,glass)
    end
    if k.detail>1 then return end
    for i=-2,1 do
        local x = i*pitch
        k:box(x+pitch/2,(valley+peak)/2-0.3,0.12,0.09,peak-valley,0.1,M.iron+0x343e41)
        Weather.streak(k,x+0.06,6.4,0.221,0.5+(seed+i)%3*0.2,1.2+(seed+i*i)%4*0.15,(seed+i)%3==0 and dirt or rust,band)
    end
    Weather.runs(k,0,6.4,0.219,23.6,15,1,seed,dirt,band)
end
