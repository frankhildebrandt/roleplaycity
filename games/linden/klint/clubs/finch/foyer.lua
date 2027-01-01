local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local coat = require("games.linden.klint.furniture.coat")
local Foyer = {}
local gold,green,black = M.lacquer+0xc59b5d,M.lacquer+0x15413e,M.lacquer+0x221f23
-- The host greets guests beside the doors. Coats hang on the west wall in front of the first sofa.
local desk = {x=-2.95,z=-0.85,w=0.56,d=0.44,h=1.12}
local rail = {y=1.76,radius=0.018,x=-6.55,from=-0.62,to=-1.95}
local palms = {{-6.35,-11.9},{6.42,-12.1},{2.35,-17.4}}
local wool = {0x2b2d33,0x6d5a42,0x3c2a2e,0x23313a}

function Foyer.furnish(site)
    site:place("klint_wohn_tischlampe",{x=desk.x-0.15,z=desk.z+0.06,lift=desk.h})
    for i,p in ipairs(palms) do site:place("krankenhaus_gruenpflanze",{x=p[1],z=p[2],yaw=i*70,lift=0.01}) end
    for _,p in ipairs({{-4.55,-3.2},{4.55,-3.2},{4.55,-14.8},{-4.75,-9}}) do
        site:place("klint_teppich_hotel",{x=p[1],z=p[2],yaw=90,lift=0.01})
    end
end

function Foyer.solids(solid)
    solid(desk.x,desk.z,desk.w,desk.d,desk.h)
    solid(rail.x,(rail.from+rail.to)/2,0.46,rail.from-rail.to+0.1,1.8)
end

local function lectern(k)
    k:bevel(desk.x,desk.h/2,desk.z,desk.w-0.06,desk.h-0.06,desk.d-0.06,green,0.05,0.02,true)
    k:bevel(desk.x,desk.h-0.02,desk.z,desk.w,0.04,desk.d,black,0.03,0.01,true)
    k:box(desk.x,0.07,desk.z,desk.w-0.02,0.1,desk.d-0.02,gold)
    if k.detail>0 then return end
    for i=-3,3 do k:box(desk.x+0.252,0.58,desk.z+i*0.05,0.008,0.84,0.01,gold) end
    Paint.sheet(k,desk.x+0.12,desk.h+0.004,desk.z-0.02,0.2,0.27,0xe9dfc6,8)
    Paint.sheet(k,desk.x+0.12,desk.h+0.006,desk.z-0.02,0.008,0.27,0x7a3a30,8)
    for i=1,5 do Paint.sheet(k,desk.x+0.165,desk.h+0.0065,desk.z-0.12+i*0.035,0.06,0.004,0x3c3a38,8) end
end

local function wardrobe(k)
    for _,z in ipairs({rail.from,rail.to}) do
        k:post(rail.x,0.02,z,0.019,rail.y+0.18,gold,nil,10)
        k:box(rail.x,0.03,z,0.42,0.03,0.05,gold)
        k:ball(rail.x,rail.y+0.22,z,0.032,gold)
    end
    k:rod(rail.x,rail.y,rail.from,rail.x,rail.y,rail.to,rail.radius,gold,10)
    if k.detail>0 then return end
    local f = k:at(rail.x,0,0,90)
    for i,z in ipairs({-0.8,-1,-1.16,-1.62}) do coat(f:at(-z,0,0,88+i*7%9),wool[i],i*4+1,rail) end
end

function Foyer.draw(k)
    lectern(k)
    wardrobe(k)
end

return Foyer
