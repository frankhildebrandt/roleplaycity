local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local client = require("engine.client").new(Game, {name = "Mira", slot = 0, hidden = true})
local rider = Game.spawn(1, "Mira")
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
assert(map.active and Atlas.groups[map.group][map.index] == Atlas.targets.klint)
client:render(1, output .. "/karte.png")
window.resize(560, 420)
client:render(1.5, output .. "/karte-klein.png")
client.hud:dismiss()
