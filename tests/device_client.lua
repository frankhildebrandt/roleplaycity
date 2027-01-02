local Client = require("engine.client")
local Game = require("games.linden")
local Simulation = require("engine.simulation")
local Templates = require("games.linden.editor.templates")
local Devices = require("tests.devices")
local shift = require("tests.shift")
local sim, devices = Simulation.new(Game), Devices.new(53)
local client = Client.new(Game, {name = "Frank", slot = 0, hidden = true}, devices)
local me, guest = sim:join(1, "Frank"), sim:join(2, "Mira")
me.state.look, guest.state.look = Templates.codes[5], Templates.codes[6]
client.camera.yaw = 0.20
window.limit(0)
window.resize(1280, 800)
local inbox, peer = Game.inbox.new(), Game.inbox.new()
local session = {inbox = inbox, players = sim.players, id = 1, count = 2, host = {flush = function() end}}
client.session = session
client.world = sim.world
client.scene:replace(sim.world, true)
local service = Game.service.new(sim, function(id, data)
    if id == 1 then session.inbox:receive(data) else peer:receive(data) end
end)
service:join(me)
service:join(guest)

function session:action(action)
    if action:sub(1, 4) == "app " then service:receive(me, action:sub(5))
    else service:result(me, action, Game.action(sim.world, me, sim.players, action)) end
    self.last = action
end

function session:voice(packet)
    assert(opus.valid(packet))
    self.destination = self.inbox.line or "room"
end

function session:move(x, z, run)
    assert(x == 0 and z == 0 and not run, "Movement leaked from device")
end

local driver = {client = client, me = me, guest = guest, peer = peer, stats = devices.stats, sim = sim}
local event = {}
window.focused = function() return not event.blur end
input.pressed = function(code) return code == event.key end
input.down = function(code) return code == event.hold end
input.repeated = function() return false end
input.position = function() return event.x or 0, event.y or 0 end
input.clicked = function(id) return event.x and id == 0 end
input.delta = function() return 0, 0 end
input.mouse = function() return false end
input.wheel = function() return event.wheel or 0 end
input.command = function() return false end
input.codepoint = function() return event.chars and table.remove(event.chars, 1) or 0 end

-- Begin or end a shift and tell the phone about the job.
function driver.shift(player, id)
    shift(player, id, sim.world.jobs)
    service.jobs:tell(player)
end

function driver.remote(data)
    sim.tick = sim.tick + 30
    service:receive(guest, data)
end

function driver.step(options, capture)
    event = options or {}
    sim.tick = sim.tick + 30
    client:control(1 / 60)
    client.actors:update(session.players, 1)
    client:render(1.35, capture and "build/" .. capture .. ".png")
end

function driver.area(id)
    for _, box in ipairs(client.hud.frame.areas) do
        if id == box.id then return box end
    end
    error("Missing " .. id .. " on screen " .. client.hud.app)
end

function driver.button(id, capture)
    local f, box = client.hud.frame, driver.area(id)
    local x, y = f.x + f.scale * (box.x + box.w/2), f.y + f.scale * (box.y + box.h/2)
    return driver.step({x = x, y = y}, capture)
end

return driver
