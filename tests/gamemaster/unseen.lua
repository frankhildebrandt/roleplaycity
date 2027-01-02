local Game = require("games.linden")
local Lift = require("games.linden.klint.kcpd.lift")
local Protocol = require("engine.protocol")
local Scene = require("tests.gamemaster.scene")
local Site = require("games.linden.klint.kcpd.site")
local Stream = require("games.linden.tattoos.stream")
-- No other service gives a hidden game master away or changes the figure meanwhile.
local s = Scene.new()
local sim = s.sim
for id = 1, 4 do s:player(id).created = true end
s:grant(1, {gamemaster = true, leadership = true})
s:grant(2, {gamemaster = true})
local me, second, near = s:player(1), s:player(2), s:player(3)
s:put(3, -108, 84)
local start = {x = me.x, z = me.z}

-- An ankle monitor officially stays where the figure disappeared.
local bonds = sim.service.police.bonds
bonds:watch(me, {radius = 50, x = me.x, z = me.z, place = "Hafen", officer = "Emil", at = 0})
s:direct("run hide", "started")
s:put(1, -60, 400)
s.f.sent = {}
bonds:update()
assert(me.state.monitor == 1 and #s:heard(1, "^police told") == 0)
bonds:watch(me)
s:put(1, start.x, start.z)

-- Two hidden game masters do not meet, but each sees everybody else.
local function seen(by) return assert(Protocol.readSnapshot(Protocol.snapshot(sim, by), Game)).players end
assert(seen(me)[1] and seen(me)[2] and seen(me)[3])
assert(s:ask(2, "direct run hide") == "started" and second.hidden)
assert(seen(me)[1] and not seen(me)[2] and seen(me)[3] and seen(second)[2] and not seen(second)[1])
assert(not seen(near)[1] and not seen(near)[2] and seen(near)[4] == nil)
assert(s:ask(2, "direct stop hide") == "ended" and seen(me)[2])

-- A call finds the line busy, and a viewer forgets the tattoos.
s:ask(3, "save " .. me.number .. " Test")
s:ask(3, "call " .. me.number)
assert(#s:heard(3, "busy") == 1 and #s:heard(1, ".") == 0)
me.ink, me.book, near.readers = true, {token = 7, count = 0, pages = {}, checks = {}, base = ""}, {[1] = {token = 7, offset = 0}}
local sent = {}
Stream.send({send = function(_, data) sent[#sent + 1] = data end}, near, me)
assert(#sent == 1 and sent[1] == "inkx 1 7")
me.ink, me.book = nil, nil

-- Nobody is in the way on a landing.
s:put(1, Site.x, Site.z + 22)
s:put(3, Site.x, Site.z + 22)
near.state.floor, me.hidden = 1, nil
assert(not Lift.ride(sim.world, me, sim.players, 1, Game.radius))
me.hidden = true
assert(Lift.ride(sim.world, me, sim.players, 1, Game.radius) and me.state.floor == 1)
me.state.floor, near.state.floor = 0, 0

-- The admin menu and the wardrobe rest, and losing the leadership does not bring the figure back.
s:put(1, -60, 200)
local look = me.state.look
for _, action in ipairs({"immortal 1", "fly", "noclip"}) do s.f:admin(me, action, "busy") end
assert(Game.characters.request(sim, me, "ch:" .. s:player(4).state.look) == "busy" and me.state.look == look)
s.f:roles(me, {gamemaster = true})
assert(not s:inbox(1).admin and me.hidden and me.flight and me.x == -60 and me.z == 200)
s:direct("stop hide", "ended")
assert(not me.hidden and math.abs(me.x - start.x) < 1 and math.abs(me.z - start.z) < 1)
