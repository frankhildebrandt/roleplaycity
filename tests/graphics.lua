local Game = require("games.linden")
local Client = require("engine.client")

local client = Client.new(Game, {name = "Frank", slot = 0, hidden = true})
local me, other = Game.spawn(1, "Frank"), Game.spawn(2, "Mira")
other.state.wave = 1.25
client.session = {players = {me, other}, id = 1, count = 2}
local function capture(name)
    local started = clock.now()
    client.actors:update(client.session.players, 1)
    client:render(1, "build/" .. name .. ".png")
    print(name, math.floor((clock.now() - started) * 1000) .. " ms")
end
capture("lindenkai")
client.session.players, client.session.count = {me}, Game.capacity
for id = 2, Game.capacity do
    local guest = Game.spawn(id, "Gast" .. id)
    guest.x = ((id - 2) % 5 - 2) * 1.2
    guest.z = 4 - math.floor((id - 2) / 5) * 1.33
    guest.yaw = math.pi + guest.x * 0.15
    client.session.players[id] = guest
end
capture("gruppe")
client.session.players, client.session.count = {me, other}, 2
client:action("editor")
capture("charakter")
client.editor:select(2)
capture("gesicht")
client.editor:select(3)
capture("haare")
client.editor:select(4)
capture("stil")
client.editor.name = other.name
client.editor:open(other)
capture("portraet")
client.editor.preview.zoom = 0.76
capture("jacke")
client.editor.preview.zoom = 1
client.editor.draft.hair, client.editor.draft.color = 8, 2
capture("scheitel")
client.editor:cancel()
client.editor.name = me.name
me.x, me.z = 0, 2
capture("eingang")
me.x, me.z = 0, -2.25
other.x, other.z = 1.8, -5.3
capture("cafe")
me.x, me.z = -2.1, -2.6
other.x, other.z = -5.4, -2.6
assert(Game.action(client.world, me, client.session.players, "use"))
assert(Game.action(client.world, other, client.session.players, "use"))
capture("tisch")
client.camera.first = true
capture("gespraech")
client.session.id, client.camera.seated = other.id, nil
capture("gegenueber")
client.session.id = me.id
assert(Game.action(client.world, me, client.session.players, "use"))
assert(Game.action(client.world, other, client.session.players, "use"))
client.camera.first, client.camera.pitch = false, 0.115
me.x, me.z = 2, 10.6
client.camera.yaw = 2.26
capture("kanal")
me.x, me.z = 48, 3.7
other.x, other.z = 49.8, 1.4
client.camera.yaw = 0
capture("brunnen")
require("tests.wardrobe")(client.scene.renderer)
window.resize(640, 480)
client.help = true
capture("hilfe")
client:action("editor")
capture("editor-klein")
client.editor:cancel()
local width, height = window.size()
assert(math.abs(width - 640) <= 1 and math.abs(height - 480) <= 1,
       ("Resizing changed the logical HUD size to %dx%d"):format(width, height))
window.resize(560, 420)
client:action("editor")
client.editor.name = string.rep("W", 16)
client.editor:select(2)
capture("gesicht-klein")
client.editor:select(4)
capture("stil-klein")
client.editor:cancel()
