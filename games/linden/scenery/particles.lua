local Rain = require("games.linden.scenery.rain")
local Spray = require("games.linden.scenery.spray")
local Fountains = require("games.linden.scenery.fountains")
local Particles = {}
Particles.__index = Particles

function Particles.new()
    return setmetatable({spray = Spray.new(), rain = Rain.new(), fountains = Fountains.new()}, Particles)
end

-- Rain falls in front of the spray in most views, so it blends over it.
function Particles:draw(renderer, world, eye, climate, camera)
    if camera and camera.submerged then return end
    self.fountains:draw(renderer, world, eye)
    self.spray:draw(renderer, world, eye, climate)
    self.rain:draw(renderer, world, eye, climate)
end

return Particles
