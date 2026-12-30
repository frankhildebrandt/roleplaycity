local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local client = require("engine.client").new(Game, {name = "Mira", slot = 0, hidden = true})
local rider = Game.spawn(1, "Mira")
rider.x, rider.z = Atlas.targets.klint.x, Atlas.targets.klint.z
local output = arg[3] or "build/klint"
assert(os.ensureDirectory(output))
client.session = {players = {rider}, id = 1, count = 1, inbox = Game.inbox.new(), action = function() end}
window.resize(1440, 900)
window.limit(0)
client.camera.lastX, client.camera.lastZ = rider.x, rider.z
assert(Game.action(client.world, rider, {rider}, "travel:klint"))
client.world.environment = Game.environment.preview(17)
client.actors:update({rider}, 1)
client:action("map")
local map = client.hud.map
assert(map.active and map:target() == Atlas.targets.klint)
client:render(1, output .. "/karte.png")
map:open(Atlas.targets.klintcentral)
map.zoom, map.cx, map.cz = 4.5, 328, 11960
client:render(1.2, output .. "/central-map.png")
map:open(Atlas.targets.klint)
window.resize(560, 420)
client:render(1.5, output .. "/karte-klein.png")
client.hud:dismiss()

-- Exercise the client dispatch path with all six tabs at the smallest supported window.
local routes = require("games.linden.klint.transit.routes")
local origin = routes.stops.hook
rider.x,rider.z = origin.x,origin.z
client.actors:update({rider}, 2)
client.session.action = function(_,action)
    assert(Game.action(client.world,rider,{rider},action),action)
end
client:action("bus")
local menu = assert(client.hud.counter)
menu:select(5)
client:render(2, output .. "/linie-klein.png")
menu.row = #menu.options
menu:ride()
assert(not client.hud.device and routes.near(rider)==routes.stops.pier)
