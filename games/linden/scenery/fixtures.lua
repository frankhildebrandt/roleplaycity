local Clocks = require("games.linden.scenery.clocks")
local Life = require("games.linden.scenery.dives.life")
local Fixtures = {}
Fixtures.__index = Fixtures

function Fixtures.new()
    return setmetatable({clocks = Clocks.new(), sea = Life.new()}, Fixtures)
end

function Fixtures:draw(renderer, camera, objects, climate, avatars)
    self.clocks:draw(renderer, camera, objects, climate)
    self.sea:draw(renderer, camera, climate, avatars)
end

return Fixtures
