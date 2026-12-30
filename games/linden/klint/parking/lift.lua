local Sites = require("games.linden.klint.parking.sites")
local Decks = require("games.linden.klint.parking.decks")
local M = require("games.linden.scenery.materials")
local Lift = {}
local brushed,oak = M.lacquer+0x9babae,M.planks+0x87563e
local steel,white = M.iron+0x283740,0x18fff2d6

-- Share the existing floor selection menu. Only the parking decks are public.
for _,p in ipairs(Sites) do
    if p.floors then
        p.order,p.names,p.name = {},{},p.address
        for n=p.floors-1,0,-1 do
            p.order[#p.order+1] = n
            p.names[n] = n==0 and "P0    Straße  /  Büro  /  WC" or "P"..n.."    Parkdeck"
        end
    end
end

function Lift.cabin(player)
    for _,p in ipairs(Sites) do
        if p.floors and math.abs(player.x-p.x-15)<1.17 and math.abs(player.z-p.z-13.35)<1.35 then return p end
    end
end

function Lift.build(b,n)
    local y = n*Decks.pitch
    for s=-1,1,2 do
        b:wall(15+s*1.41,y+1.44,13.4,0.15,2.88,3.8,brushed)
        b:box(15+s*1.29,y+0.97,13.4,0.09,0.086,3.1,steel)
        b:wall(15+s*1.1,y+1.44,11.5,0.7,2.88,0.17,steel)
    end
    b:wall(15,y+1.44,15.25,2.84,2.88,0.15,oak)
    b:wall(15,y+2.59,11.5,1.5,0.58,0.2,steel)
    b:sign("Lift   /   P"..n,15,y+2.6,11.38,0.19,180)
    b:box(15,y+2.82,13.4,1.93,0.075,2.45,white)
    b:box(13.71,y+1.41,12.58,0.13,0.77,0.36,steel)
    for i=0,b.site.floors-1 do b:box(13.79,y+1.19+i*0.14,12.58,0.04,0.084,0.084,i==n and white or brushed) end
    b:light(15,y+2.6,13.4,3.1,0xffedd6,0.77)
end

return Lift
