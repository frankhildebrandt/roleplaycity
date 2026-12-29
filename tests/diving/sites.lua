local Game = require("games.linden")
local sites = require("games.linden.places.dives")
local Terrain = Game.layout.terrain
local arrival = require("games.linden.island.arrival")
local shore = require("games.linden.island.shore")
local world = require("engine.world").new(Game.layout)
local used, lake, previous = {}, 0, 0

assert(#sites == 5)
for _, site in ipairs(sites) do
    local p, x, z = site.dive, site.x, site.z
    assert(site.id:match("^%w+$") and not used[site.id] and site.name and site.description)
    used[site.id] = true
    assert(not world:blocked(x, z, Game.radius) and Terrain.height(x, z) > Terrain.level(x, z) + 0.8)
    local players = {}
    for id = 1, 16 do
        local actor = Game.spawn(id, "Mira")
        actor.x, actor.z = arrival(world, site, actor, players, Game.radius)
        assert(actor.x and Terrain.height(actor.x, actor.z) > Terrain.level(actor.x, actor.z) + 0.8)
        players[id] = actor
    end
    assert(p.depth > previous and shore(p.x, p.z) < -30)
    assert(math.abs(Terrain.level(p.x, p.z) - Terrain.height(p.x, p.z) - p.depth) < 0.001)
    if Terrain.level(p.x, p.z) ~= Terrain.sea then lake = lake + 1 end
    previous = p.depth
    local dx, dz = p.x-x, p.z-z
    assert(math.abs(dx*math.cos(site.yaw) + dz*math.sin(site.yaw)) < 0.01)
    local last = Terrain.height(x, z)
    for i = 1, 240 do
        local y = Terrain.height(x + dx*i/240, z + dz*i/240)
        assert(math.abs(y-last) < 0.35, "Discontinuous approach at " .. site.id)
        last = y
    end
end
assert(lake == 1)
