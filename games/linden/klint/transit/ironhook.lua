local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Lantern = require("games.linden.klint.lanes.lantern")
local Terrace = require("games.linden.scenery.city.terrace")
local Street = require("games.linden.scenery.city.street")
local Refuse = require("games.linden.klint.furniture.refuse")
local Wrap = require("games.linden.scenery.traces.models.wrappers")
local Coffee = require("games.linden.scenery.traces.models.coffee")
local slab, joint = M.flags+0x7a7468, M.iron+0x4b4a45
local lamp = {lamp=1,lantern=Lantern.profile("quay"),shift=0}
local worn = {1,0.74,1.2,0.86,1.12,0.69,0.95,1.21}

-- A poured strip carries the bench behind the pavement. Waiting passengers have rubbed it pale.
local function platform(k)
    k:box(0,0.02,0,6.4,0.1,1.9,slab)
    if k.detail>1 then return end
    for i=-2,2 do Paint.sheet(k,i*1.28,0.072,0,0.02,1.9,joint) end
    if k.detail>0 then return end
    Paint.spot(k,-0.3,0.073,0.55,1.15,0.27,M.flags+0x8b8578,worn)
    Coffee.zeitung(k:at(-2.35,0.072,-0.4,24))
    Wrap.pappkern(k:at(1.55,0.072,0.6,70))
    Wrap.wickelpapier(k:at(2.9,0.072,-0.55,15))
end

local function bench(k) if k.detail<3 then Terrace.bench(k) end end
local function lantern(k) if k.detail<3 then Lantern.draw(k,lamp) end end
local function sacks(k) if k.detail<2 then Refuse.sacks.draw(k,{seed=4}) end end
local function bin(k) if k.detail<3 then Street.bin(k,{seed=5}) end end

-- The night buses of Ironhook leave from a gap between the warehouses. The stop itself stays clear in front.
return function(site)
    local x,z = -131.6,12709.4
    site.part(platform,x,z,0)
    site.part(bench,x-0.5,z-0.2,180).y = 0.07
    site.solid(x-0.5,z-0.2,2.65,0.84,0.95)
    for s=-1,1,2 do site.seat(x-0.5+s*0.56,z-0.2,180) end
    site.part(bin,x+1.7,z-0.3,0).y = 0.07
    site.solid(x+1.7,z-0.3,0.59,0.59,1.04)
    local px,pz = x+2.7,z-1.5
    site.part(lantern,px,pz-Lantern.kerb+2*Lantern.kerb,180)
    site.solid(px,pz,0.36,0.36,5.7)
    site.light(px,5.6,pz+Lantern.kerb-lamp.lantern.z,lamp.lantern.radius,lamp.lantern.rgb,lamp.lantern.power)
    site.part(sacks,-130.1,12701.1,0)
    site.solid(-130.1,12701.1,2.5,0.84,0.92)
end
