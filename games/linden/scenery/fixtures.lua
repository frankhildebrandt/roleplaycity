local Clerk = require("games.linden.klint.transit.clerk")
local Baggage = require("games.linden.klint.airport.terminal.baggage")
local Clocks = require("games.linden.scenery.clocks")
local Signals = require("games.linden.klint.signals")
local Life = require("games.linden.scenery.dives.life")
local Windows = require("games.linden.scenery.windows")
local Glass = require("games.linden.klint.kcpd.glass")
local Fixtures = {}
Fixtures.__index = Fixtures

function Fixtures.new()
    return setmetatable({
        mirrors = {}, clerk = Clerk.new(), bags = {}, clocks = Clocks.new(), sea = Life.new(), windows = Windows.new(),
        signals = {},
    }, Fixtures)
end

function Fixtures:draw(renderer, camera, objects, climate, avatars, graphics)
    Signals.lenses(self.signals,renderer,camera.eye,climate.seconds)
    self.clerk:draw(renderer, camera.eye, climate.seconds, avatars)
    Baggage.draw(self.bags, renderer, camera.eye, climate.seconds)
    self.clocks:draw(renderer, camera, objects, climate)
    if objects and not camera.reflected then self.windows:draw(renderer, camera, objects.nearby or {}) end
    Glass.draw(self.mirrors,renderer,camera,objects and objects.placements)
    self.sea:draw(renderer, camera, climate, avatars, graphics and graphics.wakes)
end

return Fixtures
