local Rings = require("games.linden.scenery.wakes.rings")
local Splash = require("games.linden.scenery.wakes.splash")
local bather = require("games.linden.scenery.wakes.bather")
local Water = require("games.linden.island.water")
local Terrain = require("games.linden.island.terrain")
local waves = require("games.linden.diving.waves")
local Wakes = {reach = 32}
Wakes.__index = Wakes

function Wakes.new()
    return setmetatable({people = {}, splash = Splash.new()}, Wakes)
end

-- The height of the water around a figure, or nothing on dry land, in a car or upstairs.
local function surface(world, actor, x, z)
    local state = actor.state
    if state.car or state.bed or (state.floor or 0) ~= 0 then return end
    local still = Water.surface(x, z)
    if Terrain.height(x, z) > still + 0.4 then return end
    return still + waves(x, z, world.environment)
end

-- Every client finds the people in the water around its camera itself. Nothing travels over the network.
function Wakes:update(renderer, world, actors, avatars, eye, time)
    local rings, people = Rings.new(), {}
    for id, actor in pairs(actors) do
        local motion = avatars[id] and avatars[id].motion
        if motion and motion.ground and (actor.x - eye.x)^2 + (actor.z - eye.z)^2 < Wakes.reach^2 then
            local level = surface(world, actor, motion.x, motion.z)
            if level then
                local track = self.people[id]
                if not track or track.motion ~= motion then track = {motion = motion} end
                people[id] = track
                bather(rings, self.splash, track, actor, motion, level, time)
            end
        end
    end
    self.people = people
    if #rings > 0 then renderer:ripple(rings) end
end

-- The drops in the air, with the clock of the renderer. They blend over the finished picture of the water.
function Wakes:draw(renderer, time)
    self.splash:draw(renderer, time)
end

return Wakes
