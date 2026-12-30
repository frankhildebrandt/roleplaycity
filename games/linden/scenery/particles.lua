local Rain = require("games.linden.scenery.rain")
local Spray = require("games.linden.scenery.spray")
local Fountains = require("games.linden.scenery.fountains")
local Drift = require("games.linden.scenery.drift")
local Runoff = require("games.linden.scenery.runoff")
local Particles = {}
Particles.__index = Particles

function Particles.new()
    return setmetatable({spray = Spray.new(), rain = Rain.new(), fountains = Fountains.new(), drift = Drift.new(),
                         runoff = Runoff.new()}, Particles)
end

-- Rain falls in front of the spray in most views, so it blends over it.
function Particles:draw(renderer, world, eye, climate, camera, graphics)
    if camera and camera.submerged then return end
    self.fountains:draw(renderer, world, eye)
    self.spray:draw(renderer, world, eye, climate)
    local snowed = climate and (climate.snow or 0) > 0
    if graphics and graphics.drift and not snowed then self.drift:draw(renderer, world, eye) end
    if graphics and graphics.runoff then self.runoff:draw(renderer, world, eye, climate) end
    self.rain:draw(renderer, world, eye, climate)
end

return Particles
