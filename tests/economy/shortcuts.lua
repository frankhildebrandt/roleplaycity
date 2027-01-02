local Client = require("engine.client")
local Game = require("games.linden")
local Fixture = require("tests.economy.fixture")
local Kit = require("tests.luggage")
local Protocol = require("engine.protocol")
local Voice = require("engine.voice")

local f = Fixture.new()
local me, inbox = f:join(1, "Nora")
local before, focused = input, window.focused
local event = {}
local function noop() end
window.focused = function() return not event.blur end
input = {
    pressed = function(code) return code == event.key or code == event.other end,
    down = function(code) return code == event.held end,
    repeated = function(code) return code == event.held end,
    codepoint = function()
        local text = event.text
        event.text = nil
        return text or 0
    end,
    mouse = noop, clicked = noop, command = function() return event.command end,
    position = function() return 0, 0 end, delta = function() return 0, 0 end, wheel = function() return 0 end,
}

local session = {game = Game, id = 1, inbox = inbox, managed = true, host = {flush = noop}, move = noop}
session.players = Protocol.readSnapshot(Protocol.snapshot(f.sim, me), Game).players
session.profile = assert(Game.characters.parse(Game.characters.packet(me, "ready")))
local count = 0
function session:action(data)
    if data:match("^app econ .+ quick ") or data:match("^app econ %d+ draw$") then
        count, self.last = count + 1, data
        if not self.hold then f:send(me, data:sub(5)) end
    end
end

local devices = require("tests.devices").new(7)
local style = require("games.linden.client")
local client = setmetatable({
    style = style, game = Game, session = session, world = f.sim.world,
    voice = Voice.new(devices), camera = require("engine.client.camera").new(),
    editor = style.editor.new({name = "Nora", hidden = true}, {}),
}, Client)
client.dispatch = function(action) client:action(action) end
client.hud = style.hud.new({}, client.dispatch)
client.gestures = style.gestures.new({}, client.dispatch)
client.editor:sync(session)

local function step(keys)
    event = keys or {}
    client:control(1/60)
end
local eight = string.byte("8")
step({key = eight})
assert(count == 0 and inbox.shortcut.status == "empty")
for i = 1, 8 do
    f:action(me, "bind " .. i .. " water", "bound")
    me.economy.pocket, me.economy.thirst = Kit.fill("pocket", {water = 2}), 3000
    local revision = me.economy.revision
    step({key = 48+i})
    assert(session.last == "app econ " .. revision .. " quick " .. i)
    assert(inbox.shortcut.status == "started" and inbox.shortcut.index == i)
    assert(f:finish(me).status == "used" and Kit.count(me.economy.pocket, "water") == 1)
    for _ = 1, 10 do step({held = 48+i}) end
    assert(count == i and inbox.keyRevision == me.economy.revision)
end

-- Modal input, focus loss and competing actions win, including the frame that opens a menu.
for _, letter in ipairs({"P", "T", "J", "I", "G", "U", "E", "F", "X"}) do
    step({key = eight, other = string.byte(letter)})
    step({key = eight, blur = true})
    client.hud:dismiss(true)
    client.gestures:close()
    client.editor:finish()
end
client.editor:open(session.players[1], true)
step({key = eight})
client.editor:finish()
client.settings = {active = true, control = noop, apply = noop}
step({key = eight})
client.settings = nil
client.gestures:open(session.players[1])
step({key = eight})
client.gestures:close()
local hud = client.hud
hud.device, hud.app, hud.number = "phone", "thread", "1000"
inbox.contacts["1000"] = {slot = 2, unread = 0}
step({key = eight, text = eight})
assert(inbox.contacts["1000"].draft == "8")
hud:dismiss(true)
inbox.call = {state = "live"}
step({key = eight})
inbox.call = nil
inbox.paused = clock.now()+120
step({key = eight})
inbox.paused = nil
step({key = eight, command = true})
step({key = string.byte("9")})
local state = session.players[1].state
for _, key in ipairs({"car", "device", "ragdoll", "wave", "activity", "lift", "carry", "bed", "climb"}) do
    state[key] = 1
    step({key = eight})
    state[key] = nil
end
assert(count == 8 and devices.stats.opens == 0)

session.hold = true
step({key = eight})
step({key = eight})
assert(inbox.shortcut.pending and count == 9)
f:action(me, "view", "ready")
inbox:receive("econ key 7 busy")
assert(inbox.shortcut.pending)
f:send(me, session.last:sub(5))
f:finish(me)
assert(not inbox.shortcut.pending and Kit.count(me.economy.pocket, "water") == 0)
f:advance(1)
local sent = #f.sent
for _ = 1, 200 do step() end
assert(count == 9 and #f.sent == sent)

-- Zero asks for the next weapon and shows the key the server chose.
session.hold = false
me.economy.pocket = Kit.fill("pocket", {knife = 1})
f:action(me, "bind 5 knife", "bound")
step({key = 48})
assert(session.last:match(" draw$") and inbox.shortcut.status == "drawn" and inbox.shortcut.index == 5)
step({key = 48})
assert(inbox.shortcut.status == "holstered" and inbox.shortcut.index == 0 and not me.state.weapon)

-- F picks up the bag in front and E looks into it. A bag behind the back keeps both keys free.
local Bags = require("games.linden.economy.bags")
local Service = require("games.linden.service")
local shadow = session.players[1]
shadow.x, shadow.z, shadow.yaw = 20, 20, 0
me.x, me.z, me.yaw = 20, 20, 0
local world, store = f.sim.world, f.sim.service.ground
local bag = Bags.new("sports")
assert(not store:book(me, me.economy, bag.key, {x = 20, z = 19, yaw = 0, floor = 0}, bag))
f.sim.service:look()
assert(inbox.ground[bag.key])
local function open()
    return Service.at(world, shadow, {managed = true, players = {shadow}, inbox = inbox})
end
local action, subject = open()
assert(action == "pockets" and subject == bag.key)
step({key = string.byte("E")})
assert(client.editor.inventory.request == "view " .. bag.key)
client.editor:finish()
shadow.yaw = math.pi
assert(not open())
shadow.yaw = 0
function session:action(data) f:send(me, data:sub(5)) end
step({key = string.byte("F")})
assert(Kit.worn(me.economy, "left").id == "sports" and not inbox.ground[bag.key] and not open())

-- Without a free hand F gets into the car behind the bag. Without a car it tells why nothing happens.
local blocking = Bags.new("suitcase")
assert(not store:book(me, me.economy, blocking.key, {x = 20, z = 19, yaw = 0, floor = 0}, blocking))
f.sim.service:look()
local dispatched
function session:action(data) dispatched = data end
local fleet = f.sim.world.vehicles
local near = fleet.nearest
local function press(gear, car)
    shadow.state.gear, dispatched = gear, nil
    fleet.nearest = function() return car end
    step({key = string.byte("F")})
    return dispatched
end
local full, car = {left = "sports", right = "coffee"}, {id = 1}
local lift = "app econ lift " .. blocking.key
assert(press(nil, car) == lift and press({left = "sports"}, car) == lift)
assert(press(full, car) == "ride" and press(full, nil) == lift)
fleet.nearest, shadow.state.gear = near, nil
input, window.focused = before, focused
