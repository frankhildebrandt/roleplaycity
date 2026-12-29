local Game = require("games.linden")
local World = require("engine.world")
local Stations = require("games.linden.diving.stations")
local Shore = require("games.linden.diving.shore")
local Dives = require("games.linden.scenery.dives")
local world = World.new(Game.layout)
local seen = {}

local function localPoint(spot,x,z)
    local c,s = math.cos(spot.yaw),math.sin(spot.yaw)
    return spot.x+x*c+z*s,spot.z+z*c-x*s
end

local function triangles(cell,detail)
    local g = Geometry.new()
    Dives.draw(g,cell,detail)
    local count = g:vertexCount()/3
    g:release()
    return count
end

assert(#Dives == 5)
for i,site in ipairs(Dives) do
    local rack = Stations[i]
    local station = world.grid:at(rack.x,rack.z)
    assert(station.rack == rack and world:blocked(rack.x,rack.z,Game.radius))
    local p = Game.spawn(i,"Eva")
    p.x,p.z = localPoint(rack,0,1.58)
    assert(not world:blocked(p.x,p.z,Game.radius) and Stations.rental(p) == rack)
    local cell = world.grid:at(site.x,site.z)
    assert(cell.dive == site and not seen[site.scene])
    seen[site.scene] = true
    local x,z = localPoint(site,1.9,0)
    assert(math.abs(x-site.buoyX)+math.abs(z-site.buoyZ)<1e-6)
    p.x,p.z,p.state.depth,p.state.air = site.x,site.z,site.depth-Shore.clearance,1
    local layer = Shore.layer(world,p,site.y)
    assert(not layer:blocked(p.x,p.z,Game.radius,p))
    for _, box in ipairs(site.scene.solids) do
        p.x,p.z = localPoint(site,box[1],box[2])
        assert(layer:blocked(p.x,p.z,Game.radius,p))
        local limit = Shore.limit(world,p,Game.radius)
        assert(limit <= math.max(0,site.depth-Shore.clearance-box[5])+0.001)
        local bottom = {x=p.x,y=site.y+0.12,z=p.z}
        local top = {x=p.x,y=site.y+site.depth,z=p.z}
        assert(world:trace(top,bottom) < 1)
    end
    if not dedicated then
        local near,middle,far = triangles(cell,0),triangles(cell,1),triangles(cell,2)
        assert(near>middle and middle>0 and far==0 and near < 20000 and middle < 5000)
        assert(triangles(station,0)>triangles(station,2))
    end
end

-- Two divers are within reach but separated by a solid pier of the sunken belfry.
local bell = Dives[2]
local a,b = Game.spawn(1,"Mira"),Game.spawn(2,"Nora")
a.x,a.z = localPoint(bell,-3.15,-5.05)
b.x,b.z = localPoint(bell,-1.15,-5.05)
a.state.depth,a.state.tank,b.state.depth,b.state.air = 3.2,0.6,3.2,0.11
assert(not Game.action(world,a,{a,b},"use") and a.state.tank==0.6 and b.state.air==0.11)
