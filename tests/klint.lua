local Game = require("games.linden")
local Plan = require("games.linden.klint.plan")
local Houses = require("games.linden.klint.houses")
local Collision = require("games.linden.vehicles.collision")
local world = require("engine.world").new(Game.layout)
local fleet = {world=world, list={}}
local player = Game.spawn(1,"Nora")
local terrain = world.terrain

for _, target in ipairs(Plan.stops) do
    assert(Game.action(world,player,{player},"travel:"..target.id),target.name)
    assert(Game.location(world,player) == target.name, target.name .. " · " .. Game.location(world,player))
end

-- Compare the submerged bed to the playable deck on both lanes and both footpaths.
local sample = terrain.sampler()
for _, bridge in ipairs(Plan.bridges) do
    local x,z = bridge.x,bridge.z
    local bed, cover = terrain.sample(x,z)
    assert(cover == "sea" and bed < terrain.sea and terrain.blocked(x,z+14))
    for side = -1, 1, 2 do
        assert(world:blocked(x,z+side*7.64,Game.radius))
        local walker = {x=x-96,z=z+side*6.1}
        world:move(walker,192,0,Game.radius)
        assert(math.abs(walker.x-x-96)<0.001,bridge.name)
        for u = x-96, x+96 do
            local lane = z+side*2.7
            assert(terrain.height(u,lane) == 0 and sample(u,lane) == 0,bridge.name)
            assert(not Collision.blocked(fleet,{},u,0,lane,side*math.pi/2),bridge.name)
        end
    end
end

local shops, seats, park, yards, houses = {},0,0,0,0
world.grid:visit(-384,11520,1200,12480,function(cell)
    if cell.style == "park" then
        park = park+1
        seats = seats+#cell.seats
    end
    if cell.freight then yards = yards+1 end
    for _, b in ipairs(cell.houses) do
        houses = houses+1
        assert(world:blocked(b.x,b.z,Game.radius))
        if b.shop then
            assert(not shops[b.shop.name],b.shop.name)
            shops[b.shop.name] = true
            assert(not world:blocked(b.x,b.z+b.facing*(b.d/2+1.6),Game.radius),b.shop.name)
        end
    end
end)
for _, list in pairs(Houses.shops) do
    for _, shop in ipairs(list) do assert(shops[shop.name],shop.name) end
end
assert(park == 32 and seats >= 40 and yards == 8)
assert(world:blocked(408,11880,Game.radius) and not world:blocked(408,11839,Game.radius))
print(("Klint · %d buildings, %d seats, %d bridges"):format(houses,seats,#Plan.bridges))
