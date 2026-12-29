local Baggage = require("games.linden.klint.airport.terminal.baggage")
local Clocks = require("games.linden.scenery.clocks")
local Life = require("games.linden.scenery.dives.life")
local Fixtures = {}
Fixtures.__index = Fixtures

function Fixtures.new()
    return setmetatable({bags = {}, clocks = Clocks.new(), sea = Life.new()}, Fixtures)
end

function Fixtures:draw(renderer, camera, objects, climate, avatars)
    Baggage.draw(self.bags, renderer, camera.eye, climate.seconds)
    self.clocks:draw(renderer, camera, objects, climate)
    self.sea:draw(renderer, camera, climate, avatars)
end

return Fixtures
