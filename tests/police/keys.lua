-- F, E and their hints on the screen: whatever a hint promises is what the key does.
local Bags = require("games.linden.economy.bags")
local Breach = require("games.linden.doors.breach")
local Handle = require("games.linden.handle")
local Locks = require("games.linden.jobs.locks")
local Scene = require("tests.police.scene")
local Kit = require("tests.luggage")
local Access = require("games.linden.klint.kcpd.access")
local Service = require("games.linden.service")
local Inbox = require("games.linden.social.inbox")
local s = Scene.new()
local sim, f, ben = s.sim, s.f, s.ben
local world, ground, police = sim.world, sim.service.ground, s.police
local controls, camera = require("games.linden.controls"), require("engine.client.camera").new()
local inbox = Inbox.new()
inbox.ground = {}
f.inbox[ben.id] = inbox

local before, focused, pressed = input, window.focused, nil
window.focused = function() return true end
input = setmetatable({pressed = function(code) return code == pressed end, down = function() return false end,
    delta = function() return 0, 0 end, mouse = function() return false end, wheel = function() return 0 end}, {__index = before})

local function view()
    return {me = ben, world = world, inbox = inbox, players = sim.players, canShop = true}
end

local function press(letter)
    local actions = {}
    pressed = string.byte(letter)
    controls(camera, 1 / 60, function(action) actions[#actions + 1] = action end, ben, inbox, view())
    pressed = nil
    return actions[1]
end

-- Collect what the screen would say, without drawing anything.
local label, rect = require("games.linden.ui.panel").label, overlay.rect
local lines
require("games.linden.ui.panel").label = function(_, text) lines[#lines + 1] = text end
overlay.rect = function() end
local fonts = {bold = {width = function() return 100 end}, body = {width = function() return 100 end}}
local function hints()
    lines = {}
    require("games.linden.klint.kcpd.menu").prompt(view(), fonts)
    if not require("games.linden.ground.prompt")(view(), fonts) then require("games.linden.vehicles.prompt")(view(), fonts) end
    require("games.linden.police.prompt")(view(), fonts)
    return table.concat(lines, " | ")
end

-- A locked door, a crowbar in the hand and a bag right behind the door sill.
local door
for _, item in ipairs(world.locks.doors) do
    local one = item.door
    if not door and not item.base and (one.floor or 0) == 0 and one.leaves and one.style ~= "gate" then
        local x, z = one.x + 1.1 * one.sin, one.z + 1.1 * one.cos
        if not world:blocked(x, z, 0.3) then
            s:put(ben, x, z, math.atan2(x - one.x, z - one.z))
            ben.state.floor = 0
            if Access.door(world, ben) == one then door = one end
        end
    end
end
Scene.shift(s.doctor, 8)
world.locks:keep({key = Locks.key(door), job = 2, lowest = s.doctor.rank.id, name = "Test"})
world.open[door.lockId] = true
s:pocket(ben, {crowbar = 1})
local bag = Bags.new("sports")
local spot = {x = ben.x - 0.5 * math.sin(ben.yaw), z = ben.z - 0.5 * math.cos(ben.yaw), yaw = 0, floor = 0}
assert(not ground:book(s.ida, s.ida.economy, bag.key, spot, bag))
inbox.ground[bag.key] = {x = spot.x, z = spot.z, yaw = 0, floor = 0, id = "sports"}
local function open() return select(2, Service.at(world, ben, {managed = true, players = {ben}, inbox = inbox})) end
assert(open() == bag.key and hints():find("E Öffnen") and not hints():find("aufbrechen"))
f:action(ben, "use " .. Kit.at(ben.economy.pocket, "crowbar"), "drawn")
assert(Breach.at(world, ben) == door and not open() and press("E") == "use")
assert(hints():find("Tür aufbrechen", 1, true) and not hints():find("Öffnen", 1, true) and hints():find("F Aufheben", 1, true))

-- The running work owns F until it stops, above everything else.
local nearest, hands = world.vehicles.nearest, require("games.linden.jobs.hands")
local near
world.vehicles.nearest = function() return near end
assert(press("F") == "app econ lift " .. bag.key)
sim.tick = sim.tick + 30
assert(sim:action(ben, "use") and police.tasks[ben] and inbox.police.task)
near = {id = 1, spec = {name = "Test"}}
assert(press("F") == "app police stop" and hints():find("Abbrechen", 1, true) and not hints():find("Aufheben", 1, true))
f:send(ben, "police stop")
assert(not police.tasks[ben] and not inbox.police.task and inbox.police:current() == "Abgebrochen.")
s:run(13)
assert(world.open[door.lockId] and not Breach.broken(world, door), "A stopped work has no effect")
f.sent = {}
f:send(ben, "police stop")
assert(#f.sent == 0)

-- With a free hand the bag comes before the car, with full hands the car comes first.
assert(press("F") == "app econ lift " .. bag.key and hints():find("F Aufheben", 1, true) and not hints():find("F   ·", 1, true))
ben.state.gear = {left = "suitcase", right = "coffee"}
assert(press("F") == "ride" and not hints():find("Aufheben", 1, true) and hints():find("F   ·", 1, true))
near = nil
assert(press("F") == "app econ lift " .. bag.key and hints():find("Hände voll", 1, true))
ben.state.gear = nil

-- The door of the own job comes before both, and the seat in a car before the door.
near = {id = 1, spec = {name = "Test"}}
inbox.job = {base = 1, rights = {}, doors = {[door.id] = true}}
assert(hands.at(world, ben, inbox) == "lock" and press("F") == "lock")
assert(hints():find("F    ·    Aufschließen", 1, true) and not hints():find("Aufheben", 1, true) and not hints():find("F   ·   ", 1, true))
ben.state.car = 1
assert(press("F") == "ride")
ben.state.car, inbox.job = nil, nil

-- Whoever has a load in the hands puts it down, whatever lies in front. A stretcher will do the same later.
near = nil
for _, load in ipairs({1, 2001}) do
    ben.state.carry = load
    assert(press("F") == "take" and not hints():find("Aufheben", 1, true))
end
ben.state.carry = nil

-- Cuffed hands see no bag at all, and F takes nothing.
ben.state.cuffs = 2
assert(Handle.at(view()) == "take" and not open() and not hints():find("Sporttasche", 1, true))
ben.state.cuffs = nil

world.vehicles.nearest, world.open[door.lockId] = nearest, nil
require("games.linden.ui.panel").label, overlay.rect = label, rect
input, window.focused = before, focused
s:close()
