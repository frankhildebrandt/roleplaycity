-- The stretchers on the screen: they follow the figures and cars as those are shown, and the rear doors open for them.
local Mesh = require("games.linden.aid.litter.mesh")
local Numbers = require("games.linden.aid.litter.numbers")
local Parts = require("games.linden.vehicles.articulation")
local Litters = require("games.linden.aid.litter")
local opening = 0.5
local meshes = {}

-- Call once per frame, after cars and people have moved and before anybody is posed.
function Litters:follow(actors, time)
    local dt = self.shown and math.max(0, math.min(0.25, time - self.shown)) or 0
    self.shown = time
    local pushers, open = {}, {}
    for _, actor in pairs(actors) do
        local id = actor.state and Numbers.pushing(actor.state)
        if id then pushers[id] = actor end
    end
    for id, litter in pairs(self.list) do
        litter.time = litter.time + dt
        self:settle(litter, pushers[id], litter.time)
        if litter.stage ~= "car" then open[litter.car] = litter end
    end
    for _, car in pairs(self.world.vehicles.list) do
        if car.spec.litter then
            local litter = open[car.id]
            car.litterAway = litter ~= nil
            -- The doors stay open as long as somebody may come back with the stretcher.
            local near = litter and litter.known and (litter.x - car.x)^2 + (litter.z - car.z)^2 < 15^2
                and math.abs(car.speed) < 0.1
            local step = dt / opening
            car.gate = math.max(0, math.min(1, (car.gate or 0) + (near and step or -step)))
        end
    end
end

function Litters:draw(renderer, camera, lod)
    for _, litter in pairs(self.list) do
        if litter.known and litter.stage ~= "car" then
            local distance = math.sqrt((litter.x - camera.eye.x)^2 + (litter.z - camera.eye.z)^2) / (lod or 1)
            if distance < 160 then
                local level = math.max(distance, camera.coarse or 0) < 22 and 0 or 1
                meshes[level] = meshes[level] or Parts.mesh(Mesh.build, level)
                renderer:draw(meshes[level], litter.x, litter.y, litter.z, litter.yaw, litter.pitch, litter.roll)
            end
        end
    end
end
