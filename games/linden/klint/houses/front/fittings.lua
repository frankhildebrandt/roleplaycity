local M = require("games.linden.scenery.materials")
local Paints = require("games.linden.klint.houses.front.paints")
local Site = require("games.linden.klint.houses.front.site")
local face = require("games.linden.scenery.traces.paint").face
local Fittings = {}
local red,brass,pipe = M.lacquer+0x8c2b22,M.iron+0xa3854e,M.iron+0x777a76
local grey,iron,hatch = M.iron+0x7e8480,M.iron+0x2f3334,M.iron+0x6a5f52
local shadow = M.iron+0x1c2021

-- The fire brigade couples its hoses to these two inlets.
function Fittings.siamese(k,x,z,seed)
    local metal,sides = seed%3==0 and brass or red,k.detail==0 and 6 or 4
    k:panel(x,0.95,z+0.005,0.44,0.3,brass)
    k:tube(x,0.95,z-0.05,x,0.93,z+0.14,0.1,0.1,sides,metal)
    for s=-1,1,2 do
        k:tube(x+s*0.04,0.93,z+0.1,x+s*0.17,0.9,z+0.26,0.075,0.075,sides,metal)
        if k.detail==0 then k:tube(x+s*0.16,0.9,z+0.25,x+s*0.19,0.895,z+0.29,0.09,0.09,sides,brass) end
    end
end

-- Two or three gas meters hang on a rail and share one riser.
function Fittings.meters(k,x,z,seed)
    local n = 2+seed%2
    k:tube(x-0.3*n/2,1.52,z+0.09,x+0.3*n/2,1.52,z+0.09,0.03,0.03,5,pipe)
    k:tube(x+0.3*n/2,-0.05,z+0.09,x+0.3*n/2,1.54,z+0.09,0.03,0.03,5,pipe)
    for i=1,n do
        local u = x+(i-(n+1)/2)*0.3
        k:box(u,1.2,z+0.1,0.22,0.3,0.18,grey)
        if k.detail==0 then
            k:panel(u,1.25,z+0.195,0.13,0.09,0xd5d2c4)
            k:box(u,1.43,z+0.09,0.05,0.16,0.05,pipe)
        end
    end
end

function Fittings.vent(k,x,z,seed)
    local y,h = seed%2==0 and 0.28 or 3.42,0.24
    k:panel(x,y,z,0.5,h+0.06,pipe)
    k:panel(x,y,z+0.008,0.44,h,shadow)
    if k.detail>0 then return end
    for i=-1,1 do k:panel(x,y+i*h/3.2,z+0.014,0.44,0.022,pipe) end
end

-- Layers of bills torn down to different depths, the last one hanging by a corner.
function Fittings.bills(k,x,z,seed)
    local paper = Paints.paper
    for i=0,2 do
        local w,h = 0.3+(seed+i*3)%4*0.045,0.42+(seed+i*5)%5*0.06
        face(k,x+((seed+i*7)%5-2)*0.022,1.5+((seed+i*11)%7-3)*0.1,z+0.004+i*0.005,w,h,paper[(seed+i*2)%#paper+1],(seed+i)%7-3)
    end
    if k.detail>0 then return end
    local torn = paper[(seed+5)%#paper+1]
    k:tri(x-0.17,1.32,z+0.02,x+0.02,1.2,z+0.02,x-0.1,1.62,z+0.02,torn)
    k:tri(x+0.03,1.75,z+0.02,x+0.19,1.58,z+0.02,x+0.2,1.84,z+0.02,torn)
end

function Fittings.stickers(k,x,z,seed)
    if k.detail>0 then return end
    for i=0,4 do
        face(k,x+((seed+i*13)%9-4)*0.032,1.15+((seed+i*29)%11)*0.08,z+0.004+i*0.002,0.07+(seed+i)%3*0.03,0.06+(seed+i*2)%3*0.02,
            Paints.spray[(seed+i*3)%#Paints.spray+1],(seed*i)%31-15)
    end
end

-- Steel conduit up the pier with a junction box at the top.
function Fittings.conduit(k,x,z,seed)
    k:box(x,2.1,z+0.02,0.045,3.3,0.05,pipe)
    if k.detail==0 then k:box(x,0.95+seed%3*0.4,z+0.04,0.2,0.28,0.12,grey) end
end

-- The two leaves of a cellar stair lie flush in the sloped apron.
function Fittings.hatch(k,x,z)
    local function plate(left,right,near,far,lift,color)
        local a,b = Site.apron(near)+lift,Site.apron(far)+lift
        k:tri(left,b,z+far,right,b,z+far,right,a,z+near,color)
        k:tri(left,b,z+far,right,a,z+near,left,a,z+near,color)
    end
    plate(x-0.8,x+0.8,0.1,1.36,0.006,iron)
    for s=-1,1,2 do
        local middle = x+s*0.38
        plate(middle-0.34,middle+0.34,0.16,1.3,0.011,hatch)
        if k.detail==0 then plate(middle-0.06,middle+0.06,1.06,1.16,0.015,iron) end
    end
end

return Fittings
