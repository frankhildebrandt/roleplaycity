local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Bike = require("games.linden.klint.community.project_bike")
local Tools = require("games.linden.scenery.traces.models.tools")
local Garage = require("games.linden.scenery.traces.models.garage")
local iron,steel,oak,red = M.iron+0x2c3134,M.iron+0xa9b0b3,M.planks+0x7b5539,0x9c3526

-- A steel bench stands free, so two people can work on one engine. Local X runs along it.
return function(k,length,depth,height)
    for s=-1,1,2 do for t=-1,1,2 do k:box(s*(length/2-0.06),height/2-0.04,t*(depth/2-0.06),0.08,height-0.08,0.08,iron) end end
    k:box(0,0.22,0,length-0.1,0.04,depth-0.1,iron)
    k:box(0,height-0.04,0,length,0.08,depth,oak)
    if k.detail>0 then return end
    for s=-1,1,2 do k:box(0,height-0.04,s*(depth/2+0.006),length,0.05,0.012,iron) end
    local top = k:at(0,height,0)
    Paint.sheet(top,0.1,0.003,0,0.8,0.6,M.wear+0x3a3735,4)
    for s=-1,1,2 do top:box(0.1+s*0.14,0.08,0,0.05,0.16,0.3,red) end
    Bike.engine(top:at(0.1,-0.13,0))
    Tools.schraubenschale(top:at(-0.56,0,0.2,12))
    Tools.maulschluessel(top:at(-0.55,0.003,-0.05,62))
    Tools.schraubendreher(top:at(-0.38,0.003,-0.26,25))
    Tools.hammer(top:at(0.68,0.003,0.24,78))
    for i=0,2 do top:post(0.58+i*0.11,0,-0.26+i%2*0.06,0.042,0.11,i==1 and red or steel,nil,12) end
    local shelf = k:at(0,0.24,0)
    Garage.batterie(shelf:at(-0.5,0,0,8))
    Garage.oelkanister(shelf:at(0.02,0,0.05,-14))
    Tools.werkzeugkasten(shelf:at(0.52,0,0,5))
end
