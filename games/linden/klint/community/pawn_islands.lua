local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Goods = require("games.linden.klint.community.pawn_goods")
local Lost = require("games.linden.scenery.traces.models.lost")
local Balcony = require("games.linden.scenery.traces.models.balcony")
local Lastcall = require("games.linden.scenery.traces.models.lastcall")
local oak,oxblood,iron,gold = M.planks+0x6b4a35,0x4f2019,M.iron+0x33383b,0xffcf5c
local Islands = {}

-- A low platform lifts the instruments off the floor.
function Islands.platform(k,length,depth,height)
    k:box(0,height/2-0.02,0,length,height-0.04,depth,oxblood)
    k:box(0,height-0.02,0,length+0.04,0.04,depth+0.04,oak)
    if k.detail>0 then return end
    Paint.sheet(k,0,height+0.004,0,length-0.16,depth-0.16,M.wear+0x3a3f48)
    for s=-1,1,2 do k:box(0,height-0.05,s*(depth/2+0.005),length,0.016,0.012,gold) end
end

-- Three steps grow narrower towards the top, so both sides can be seen. Local X runs along the shelf.
function Islands.steps(k,length,depth,height)
    k:box(0,0.1,0,length,0.2,depth,oxblood)
    k:box(0,0.215,0,length,0.03,depth,oak)
    k:box(0,0.915,0,length,0.03,depth*0.72,oak)
    k:box(0,height-0.015,0,length,0.03,depth*0.5,oak)
    for i=-1,1 do
        k:box(i*(length/2-0.03),0.56,0,0.05,0.68,depth*0.72,iron)
        k:box(i*(length/2-0.03),(0.93+height-0.03)/2,0,0.05,height-0.96,depth*0.5,iron)
    end
    if k.detail>0 then return end
    for s=-1,1,2 do
        k:box(0,0.915,s*depth*0.36,length,0.02,0.012,gold)
        for i=0,5 do Goods.ticket(k,(i-2.5)*0.44,0.86,s*(depth*0.36+0.01),i%3*6-6) end
    end
    local middle,top = k:at(0,0.93,0),k:at(0,height,0)
    Lost.fotoapparat(middle:at(-1.1,0,0.06,14))
    Balcony.fernglas(middle:at(-0.78,0,0.04,-18))
    Lost.fotoapparat(middle:at(-0.4,0,-0.02,-170))
    Lost.kopfhoerer(middle:at(0.34,0,0.08,24))
    Lastcall.mundharmonika(middle:at(0.66,0,0.1,-12))
    for i=0,2 do middle:post(0.95+i*0.14,0,-0.05+i%2*0.1,0.04,0.17+i*0.03,({0xc9d1d5,gold,0x8d5b38})[i+1],0.055,12) end
    Lost.pausenradio(top:at(-0.55,0,0,-6))
end

return Islands
