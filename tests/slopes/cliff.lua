local Game = require("games.linden")
local Simulation = require("engine.simulation")

-- The north shore of The Breakers is as steep as the cliff where a player walked straight out of the sea.
local site = {x = 780, top = 12566, sea = 12554}
local sim = Simulation.new(Game)
local p = assert(sim:join(1, "Mira"))

local function put(x, z)
    p.x, p.z, p.yaw, p.speed = x, z, 0, 0
    p.state.depth, p.state.lift, p.vertical, p.wading, p.shore = nil, nil, nil, nil, nil
end

local function run(seconds, move, each)
    for i = 1, math.ceil(seconds / sim.dt) do
        sim:input(p, move)
        sim:step()
        if each then each(i) end
    end
end

local function dry() return sim.world:height(p.x, p.z) > sim.world.terrain.sea + 0.5 end

-- Every pace and every angle towards the land, in small steps as well as in large ones.
for _, pace in ipairs({{0.05}, {0.3}, {1}, {1, true}, {1, true, true}}) do
    for _, angle in ipairs({0, 0.5, -0.5, 1.2, -1.2}) do
        local size = pace[1]
        local move = {x = size * math.sin(angle), z = size * math.cos(angle), run = pace[2], control = pace[3]}
        put(site.x, site.sea)
        run(size < 0.1 and 20 or 12, move, function() assert(not dry(), "walked up the cliff") end)
        if size == 1 and math.abs(angle) < 1 then assert(p.z > site.top - 6, "the swimmer reaches the foot of the cliff") end
    end
end

-- Jumping at the cliff again and again gains nothing either.
put(site.x, site.sea)
run(20, {x = 0, z = 1}, function(i)
    if i % 9 == 0 then sim:action(p, "jump") end
    assert(not dry(), "jumped up the cliff")
end)

-- A ledge in the open that no wall guards stops a walker as well. Only climbing leads up.
put(108.04, 11663.83)
run(2, {x = -0.4, z = -1}, function()
    assert(sim.world:height(p.x, p.z) < 0.5, "walked up a ledge of two metres and a half")
end)
