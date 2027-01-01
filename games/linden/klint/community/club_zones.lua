local M = require("games.linden.scenery.materials")
local Zones = require("games.linden.klint.room_zones")
local Paint = require("games.linden.scenery.traces.paint")
local Floor = {}

-- Posts carry the beams. Low screens set the games corner and the council table apart from the bar.
function Floor.layout(club,tables,pendants,islands)
    return {
        ceiling=3.8, wood=M.planks+0x5a3d2b, panel=M.planks+0x4a3226, iron=M.iron+0x2b3033,
        ink=club.ink, shade=club.trim, tables=tables, pendants=pendants, islands=islands,
        posts={{-1.05,-5.8},{-1.05,-11.6},{1.9,-5.8},{1.9,-11.6}},
        screens={{-2.65,-10.4,3.2,0.14,1.15},{1.9,-12,0.14,3.7,1.15}},
    }
end

function Floor.fit(b)
    for _,s in ipairs(Zones.solids(b.design.zones)) do b:solid(s[1],s[5]/2,s[2],s[3],s[5],s[4]) end
    for _,p in ipairs(b.design.zones.pendants) do b:light(p[1],p[3]-0.1,p[2],3.2,0xffcf94,0.7) end
end

-- A bordered rug lies under the council table and another one under the cue table.
local function rug(k,x,z,w,d,color,ink)
    Paint.sheet(k,x,0.005,z,w,d,M.wear+color)
    for s=-1,1,2 do
        Paint.sheet(k,x+s*(w/2-0.12),0.007,z,0.05,d-0.2,ink)
        Paint.sheet(k,x,0.007,z+s*(d/2-0.12),w-0.29,0.05,ink)
    end
end

function Floor.draw(k,club)
    Zones.draw(k,club.zones)
    if k.detail>0 then return end
    rug(k,4.9,-12.5,3.9,5.9,club.rug,club.ink)
    rug(k,-4.5,-13.4,3.3,4.3,club.rug,club.ink)
end

return Floor
