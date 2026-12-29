local Clocks = require("games.linden.scenery.clocks")
local Life = require("games.linden.scenery.dives.life")
local Windows = require("games.linden.scenery.windows")
local Fixtures = {}
Fixtures.__index = Fixtures

function Fixtures.new()
    return setmetatable({clocks = Clocks.new(), sea = Life.new(), windows = Windows.new()}, Fixtures)
end

function Fixtures:draw(renderer, camera, objects, climate, avatars)
    self.clocks:draw(renderer, camera, objects, climate)
    if objects and not camera.reflected then self.windows:draw(renderer, camera, objects.nearby or {}) end
    self.sea:draw(renderer, camera, climate, avatars)
end

return Fixtures
