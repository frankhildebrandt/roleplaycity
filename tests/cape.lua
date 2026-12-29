local Game = require("games.linden")
local Cape = require("games.linden.places.cape.world")
local Plan = require("games.linden.places.cape.plan")
local targets = require("games.linden.places.cape")
local Visit = require("tests.cape_visit")
local mesh = require("tests.cape_mesh")
local trails = require("tests.cape_trails")
local world = require("engine.world").new(Game.layout)
world.vehicles = require("games.linden.vehicles").new(world)

local function arrivals(site)
    local party = {}
    for i = 1, Game.capacity do
        local player = Visit.arrive(world,site,party,i)
        for j = 1, i-1 do
            assert((party[j].x-player.x)^2 + (party[j].z-player.z)^2 >= (2*Game.radius)^2)
        end
    end
    for _, player in ipairs(party) do
        Visit.walk(world,site,player,0,10.1)
        Visit.walk(world,site,player,0,0)
    end
end

local function footprint(site, cell)
    assert(site == cell.cape and cell.name == site.target.name)
    assert(#cell.plots == 0 and #cell.buildings == 0)
    for _, box in ipairs(site.solids) do
        assert(math.abs(box.x-cell.x)+box.w/2 < 24 and math.abs(box.z-cell.z)+box.d/2 < 24)
        local y = world:height(box.x,box.z)
        if box.y < y+world.clearance and box.y+box.h > y+0.04 then
            assert(world:blocked(box.x,box.z,Game.radius), "Solid missing at " .. site.target.name)
        end
    end
    for v = 0, 12, 0.5 do
        for u = -0.75, 0.75, 0.75 do
            local x,z = site.x+u, site.z+v*site.facing
            local _, cover = Game.layout.terrain.sample(x,z)
            assert(cover == "town" and not cell.nature.clear(x,z,0.55))
            if v > 2.4 or u == 0 then assert(not world:blocked(x,z,Game.radius), site.target.name) end
        end
    end
    for _, seat in ipairs(cell.seats) do assert(math.abs(world:height(seat.x,seat.z)-site.y) < 0.02) end
end

-- Reach the eyepiece, rear chart, landing spot, graves and ore wagon from the entrance.
local visits = {
    stern = {{0,0.55},{-1.6,0.55},{-1.6,-3.3},{0,-3.3}},
    seefunk = {{0,1.3},{-3.4,1.3},{-3.4,-3.1},{1.67,-3.1}},
    bergwacht = {{0,5.13},{11,5.13},{14,0}},
    kapelle = {{0,6.27},{7.68,6.27},{7.68,-5.24},{5.11,-5.24}},
    schiefer = {{0,4},{4.55,4},{6.14,4},{6.14,0},{6.14,-3.2},{3,-3.2}},
}

local function activity(site)
    local player = Visit.arrive(world,site,{},1)
    Visit.walk(world,site,player,0,10.1)
    for _, point in ipairs(visits[site.target.id]) do Visit.walk(world,site,player,unpack(point)) end
    if site.target.id ~= "bergwacht" then return end
    for dx = -7.5, 7.5, 0.5 do
        for dz = -7.5, 7.5, 0.5 do
            if dx*dx+dz*dz <= 7.5^2 then
                local x, z = player.x+dx, player.z+dz
                assert(not world:blocked(x,z,Game.radius) and math.abs(world:height(x,z)-site.y) < 0.01)
                assert(world:trace({x=x,y=site.y+0.05,z=z},{x=x,y=site.y+30,z=z}) == 1)
            end
        end
    end
end

local seen, places = {}, {stern=4,seefunk=2,bergwacht=4,kapelle=8,schiefer=4}
assert(#targets == 5 and #Cape.sites == #targets)
for i, site in ipairs(Cape.sites) do
    local target = site.target
    assert(target == targets[i] and target.x < 200 and target.z < -4200)
    assert(not seen[target.id] and #site.seats == places[target.id])
    seen[target.id] = true
    local cell = world.grid:at(site.x,site.z)
    footprint(site,cell)
    trails(world,site,Plan.sites[i])
    arrivals(site)
    activity(site)
    Visit.leave(world,site,Visit.sit(world,site))
    mesh(cell)
end
