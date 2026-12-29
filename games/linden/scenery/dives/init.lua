local Buckets = require("engine.world.buckets")
local Frame = require("games.linden.scenery.coast.frame")
local Stations = require("games.linden.diving.stations")
local Water = require("games.linden.island.water")
local Rack = require("games.linden.scenery.dives.rack")
local Bed = require("games.linden.scenery.dives.bed")
local Dives = {}
local cells, solids = Buckets.new(48), Buckets.new(48)
local scenes = {
    tauchriff = require("games.linden.scenery.dives.reef"),
    tauchglocke = require("games.linden.scenery.dives.bell"),
    tauchkahn = require("games.linden.scenery.dives.wreck"),
    tauchkabel = require("games.linden.scenery.dives.cable"),
    tauchbruch = require("games.linden.scenery.dives.quarry"),
}

local function register(box)
    local c,s = math.abs(box.cos), math.abs(box.sin)
    local dx,dz = (box.w*c + box.d*s)/2, (box.d*c + box.w*s)/2
    solids:add(box, box.x+24-dx, box.z+24-dz, box.x+24+dx, box.z+24+dz)
end

-- Keep the arrival lane and descent line clear. Large underwater volumes use the same local axes as the art.
for i, rack in ipairs(Stations) do
    local site = rack.site
    local p, scene = site.dive, assert(scenes[site.id])
    local c, s = rack.cos, rack.sin
    local entry = {x=p.x, y=Water.level(p.x,p.z)-p.depth, z=p.z, yaw=rack.yaw,
        depth=p.depth, scene=scene, number=i, buoyX=p.x+1.9*c, buoyZ=p.z-1.9*s}
    Dives[i] = entry
    cells:add(rack, rack.x+24,rack.z+24, rack.x+24,rack.z+24)
    cells:add(entry, p.x+24,p.z+24, p.x+24,p.z+24)
    register(rack)
    for _, bounds in ipairs(scene.solids) do
        local x,z,w,d,h = unpack(bounds)
        register({x=p.x+x*c+z*s, z=p.z+z*c-x*s, y=entry.y-0.1, cos=c, sin=s,
            w=w, d=d, h=h+0.1, volume=true})
    end
end

function Dives.populate(cell)
    local list = solids:at(cell.x, cell.z)
    if list then
        for _, box in ipairs(list) do cell.solids[#cell.solids+1] = box end
    end
    local here = cells:at(cell.x, cell.z)
    if not here then return end
    for _, spot in ipairs(here) do
        if spot.scene then cell.dive = spot else cell.rack = spot end
    end
end

function Dives.draw(g, cell, detail)
    local rack, site = cell.rack, cell.dive
    if rack then Rack.draw(Frame.new(g,cell,rack,detail)) end
    if not site or detail > 1 then return end
    local k = Frame.new(g,cell,site,detail)
    Bed.draw(k,site)
    site.scene.draw(k)
end

function Dives.label(fonts, cell)
    if cell.rack then Rack.label(fonts,cell.rack) end
end

function Dives.lights(renderer, cell, power)
    local rack = cell.rack
    if rack and power > 0 then
        renderer:light(rack.x+rack.sin*0.52, rack.y+2.1, rack.z+rack.cos*0.52, 4.2, 0xffdfa1, 0.92*power)
    end
end

return Dives
