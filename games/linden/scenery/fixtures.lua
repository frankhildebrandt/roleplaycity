local Clerk = require("games.linden.klint.transit.clerk")
local DJs = require("games.linden.klint.clubs.djs")
local Bartenders = require("games.linden.klint.clubs.bartenders")
local Locksmiths = require("games.linden.police.locksmiths")
local Baggage = require("games.linden.klint.airport.terminal.baggage")
local Scanner = require("games.linden.klint.airport.scanner")
local Clocks = require("games.linden.scenery.clocks")
local Hatches = require("games.linden.scenery.hatches")
local Signals = require("games.linden.klint.signals")
local Life = require("games.linden.scenery.dives.life")
local Windows = require("games.linden.scenery.windows")
local Glass = require("games.linden.klint.kcpd.glass")
local FarRooms = require("games.linden.klint.far_rooms")
local Fixtures = {}
Fixtures.__index = Fixtures

function Fixtures.new()
    return setmetatable({
        mirrors = {}, clerk = Clerk.new(), bags = {}, scanner = {}, clocks = Clocks.new(), sea = Life.new(), windows = Windows.new(),
        signals = {}, djs = DJs.new(), bartenders = Bartenders.new(), locksmiths = Locksmiths.new(), hatches = Hatches.new(),
        farRooms = FarRooms.new(),
    }, Fixtures)
end

-- The club staff and the locksmiths belong to every pass that shows avatars, including their shadows.
function Fixtures:people(renderer, camera, climate, avatars)
    self.djs:draw(renderer, camera, climate.seconds)
    self.bartenders:draw(renderer, camera, climate.seconds, avatars)
    self.locksmiths:draw(renderer, camera, climate.seconds, avatars)
end

function Fixtures:contacts(renderer, camera)
    self.djs:contacts(renderer, camera)
    self.bartenders:contacts(renderer, camera)
    self.locksmiths:contacts(renderer, camera)
end

function Fixtures:draw(renderer, camera, objects, climate, avatars, graphics, world)
    Signals.lenses(self.signals,renderer,camera.eye,climate.seconds)
    self.clerk:draw(renderer, camera.eye, climate.seconds, avatars)
    Baggage.draw(self.bags, renderer, camera.eye, climate.seconds)
    Scanner.draw(self.scanner, renderer, camera.eye)
    self.clocks:draw(renderer, camera, objects, climate)
    if world then self.hatches:draw(renderer, camera, world) end
    if objects and not camera.reflected then self.windows:draw(renderer, camera, objects.nearby or {}) end
    if not camera.reflected then self.farRooms:draw(renderer, camera.eye, climate.lamps or 0) end
    Glass.draw(self.mirrors,renderer,camera,objects and objects.placements)
    self.sea:draw(renderer, camera, climate, avatars, graphics and graphics.wakes)
end

return Fixtures
