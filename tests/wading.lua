-- People stir the water they really touch: feet, bodies and swimmers do, piers, dry sand and divers in the deep do not.
-- Every stroke differs by chance, so the comparison takes the middle of it.
local chance = math.random
math.random = function() return 0.5 end
local Wakes = require("games.linden.scenery.wakes")
local Terrain = require("games.linden.island.terrain")
local Water = require("games.linden.island.water")
local Motion = require("games.linden.character.motion")
local Game = require("games.linden")
local rig = Rig.new("assets/characters/male.glb")
local original, made, released = Geometry, 0, 0
Geometry = {new = function()
    local mesh = {count = 0}
    function mesh:drop() self.count = self.count + 1 end
    function mesh:upload() made = made + 1 end
    function mesh:release() released = released + 1 end
    return mesh
end}

-- The first place on the way out to sea that is deep enough.
local function place(depth)
    for i = 0, 800 do
        local x, z = 3300 + 0.2 * i, -2180
        if Water.level(x, z) - Terrain.height(x, z) >= depth then return x, z end
    end
    error("No water at the beach")
end

local function rings(list)
    local found = {}
    for at = 1, #list, 7 do
        found[#found + 1] = {x = list[at], z = list[at + 1], radius = list[at + 2], slope = list[at + 3], length = list[at + 4],
                             foam = list[at + 5], life = list[at + 6]}
    end
    return found
end

-- Move somebody along the shore for some seconds. Return all rings and how many crowns of drops rose.
local function act(view)
    local x, z = place(view.depth)
    local actor, all, before = Game.spawn(1, "Anne"), {}, made
    actor.speed, actor.x, actor.z, actor.yaw, actor.distance = view.speed or 0, x, z, 0, 0
    for key, value in pairs(view.state or {}) do actor.state[key] = value end
    local motion, wakes = Motion.new(rig:pose(), 1), Wakes.new()
    local renderer = {ripple = function(_, list)
        assert(#list % 7 == 0)
        for _, ring in ipairs(rings(list)) do all[#all + 1] = ring end
    end, particles = function() end}
    for i = 0, 60 * (view.seconds or 3) do
        local time = i / 60
        actor.z, actor.distance = z - actor.speed * time, actor.speed * time
        if view.move then view.move(actor, time) end
        motion:apply(actor, time)
        motion.ground = (view.floor or Terrain.height(motion.x, motion.z)) + (actor.state.lift or 0)
        wakes:update(renderer, {}, {actor}, {{motion = motion}}, view.eye or actor, time)
        wakes:draw(renderer, time)
    end
    return all, made - before, wakes
end

local function mean(list, field)
    local sum = 0
    for _, ring in ipairs(list) do sum = sum + ring[field] end
    return sum / math.max(1, #list)
end

local still = act({depth = 0.5})
local walk, run = act({depth = 0.5, speed = 1.5}), act({depth = 0.5, speed = 4.5})
assert(#still >= 1 and #still <= 4, "Whoever stands stirs the water now and then")
assert(#walk > 3 * #still and mean(walk, "slope") > mean(still, "slope"), "Walking makes no waves")
assert(mean(run, "slope") > mean(walk, "slope") and mean(run, "foam") > 4 * mean(walk, "foam"), "Running does not churn the water")

-- In shallow water each step comes down on the surface.
local _, steps = act({depth = 0.06, speed = 4.5})
assert(steps >= 4, "Running in shallow water throws up " .. steps .. " crowns")
local _, slow = act({depth = 0.06, speed = 0.7})
assert(slow < steps, "A stroll splashes like a run")
local function jump(actor, time)
    local air = time - 1
    actor.state.lift = air > 0 and air < 0.8 and 3.92 * air - 4.9 * air * air or nil
end
local landing, crowns = act({depth = 0.3, move = jump})
local highest = 0
for _, ring in ipairs(landing) do highest = math.max(highest, ring.foam) end
assert(crowns >= 1 and crowns <= 4 and highest > 0.5, "A jump lands without a splash")

-- Swimmers leave a trail, divers none until they come up.
local trail = act({depth = 2.4, speed = 1.35, state = {depth = 0, air = 1}})
assert(#trail > 12 and mean(trail, "life") > mean(walk, "life"), "Swimmers draw no trail")
assert(#act({depth = 4, speed = 1.35, state = {depth = 2, air = 1}}) == 0, "A diver ruffles the surface")
local rise, burst = act({depth = 4, state = {depth = 2, air = 1}, seconds = 2, move = function(actor, time)
    actor.state.depth = math.max(0, 2 - 1.35 * time)
end})
assert(#rise >= 1 and burst == 1, "Coming up breaks the surface once")

-- Nothing happens on a pier, on dry sand, in a car or far away.
assert(#act({depth = 1, speed = 1.5, floor = Water.sea + 1}) == 0, "Somebody on a pier makes waves")
assert(#act({depth = -0.8, speed = 1.5}) == 0, "Dry sand makes waves")
assert(#act({depth = 0.5, speed = 1.5, state = {car = 1}}) == 0)
assert(#act({depth = 0.5, speed = 1.5, eye = {x = 0, z = 0}}) == 0)

-- Drops go when they have landed, and a crowd never fills the memory.
local _, _, wakes = act({depth = 0.06, speed = 4.5})
wakes:draw({particles = function() error("Drops hang in the air") end}, 9)
for _ = 1, 100 do wakes.splash:throw(0, 0, 0, 0, 0, 1, 10) end
assert(#wakes.splash.drops == wakes.splash.limit)
wakes:draw({particles = function() end}, 20)
assert(#wakes.splash.drops == 0 and released > 0)
Geometry, math.random = original, chance
