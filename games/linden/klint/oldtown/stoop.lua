local Cargo = require("games.linden.scenery.traces.models.cargo")
local Garage = require("games.linden.scenery.traces.models.garage")
local Yard = require("games.linden.scenery.traces.models.yard")
local Tools = require("games.linden.scenery.traces.models.tools")
local Rigging = require("games.linden.scenery.traces.models.rigging")
local Returns = require("games.linden.scenery.traces.models.returns")
local Paint = require("games.linden.scenery.traces.paint")
local M = require("games.linden.scenery.materials")
local Stoop = {}

-- Small props stay in the recess along the wall, away from doors and the through path.
local goods = {
    [118]={{Cargo.holzpalette,-4.76,0.49,4},{Rigging.tauschnecke,-3.65,0.55,0}},
    [120]={{Yard.hoftonne,4.68,0.56,-8},{Yard.kartonbund,1.33,0.54,10}},
    [122]={{Yard.papierschnur,-2.14,0.38,7},{Yard.papierschnur,-1.69,0.47,-5}},
    [124]={{Garage.altreifen,5.63,0.57,0},{Garage.felge,4.96,0.5,-19}},
    [126]={{Tools.lackdose,-1.38,0.39,-9},{Tools.werkzeugkasten,-2,0.48,4}},
    [128]={{Garage.oelkanister,-5.7,0.44,12}},
    [125]={{Returns.pfandkiste,3.02,0.45,7}},
    [127]={{Garage.kabeltrommel,-6.69,0.51,12}},
    [129]={{Cargo.bruchkiste,-3.71,0.55,6}},
    [131]={{Yard.wassereimer,3.71,0.44,0},{Yard.hofbesen,4.15,0.42,4}},
    [133]={{Yard.flaschenkorb,2.4,0.39,5}},
    [135]={{Rigging.netzrolle,5.71,0.52,-10}},
}

function Stoop.draw(k,b)
    local x,z = b.plaque,b.d/2
    k:bevel(x,2.11,z+0.244,0.54,0.275,0.083,M.iron+0x9a8358,0.016)
    Paint.face(k,x,2.11,z+0.287,0.504,0.241,M.iron+0x1e302e)
    if k.detail>0 then return end
    for s=-1,1,2 do Paint.face(k,x+s*0.222,2.11,z+0.294,0.024,0.024,0xbaa375,45) end
    for _,item in ipairs(goods[tonumber(b.number)]) do
        item[1](k:at(item[2],0.172,z+item[3],item[4]))
    end
end

function Stoop.label(fonts,b)
    local u,v = b.plaque,b.d/2+0.307
    fonts.bold:sign(b.number,b.x+u*b.cos+v*b.sin,2.11,b.z-u*b.sin+v*b.cos,0.157,b.yaw,0xe3cc96,0.025)
end

return Stoop
