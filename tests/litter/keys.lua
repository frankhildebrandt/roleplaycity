-- F and E do what the hint on the screen says, with a stretcher, a bag, a car and somebody hurt side by side.
local Chassis = require("games.linden.vehicles.chassis")
local Game = require("games.linden")
local Hurt = require("games.linden.influence.catalog").hurt
local Numbers = require("games.linden.aid.litter.numbers")
local Poses = require("games.linden.gestures.poses")
local Postures = require("games.linden.postures")
local Style = require("games.linden.client")
local controls = require("games.linden.controls")
local service = require("games.linden.service")
local world = require("engine.world").new(Game.layout)
Game.prepare(world)
local original, focused = input, window.focused
local pressed, labels, sent, seated
window.focused = function() return true end
input = setmetatable({
    pressed = function(code) return code == pressed end, down = function() return false end,
    clicked = function() return false end, position = function() return 0, 0 end, mouse = function() return false end,
    wheel = function() return 0 end, delta = function() return 0, 0 end,
}, {__index = original})
local font = {width = function(_, text) return 8 * #text end, draw = function(_, text) labels[#labels+1] = text end}
local hud = Style.hud.new({bold = font, body = font, serif = font, light = font}, function() end)

local car
for _, other in pairs(world.vehicles.list) do if other.kind == 17 and other.z < 0 then car = other end end
local litter = world.litters:add(1, car.id)
local me, other = Game.spawn(1, "Nora"), Game.spawn(2, "Emil")
me.created, other.created = true, true
local inbox = {ground = {}}
local view = {me = me, inbox = inbox, world = world, players = {me, other}, canShop = true, active = true}

-- Everything in a row in front: what lies "a" metres ahead and "b" to the side.
local x, z = -108, 80
local function at(a, b) return x + (a or 0), z + (b or 0) end

local function press(letter)
    pressed, sent = string.byte(letter), nil
    controls({yaw = 0, orbit = function() end}, 1/60, function(action) sent = sent or action end, me, inbox, view)
    pressed = nil
    if sent ~= "use" then return sent end
    local what, key = service.at(world, me, {managed = true, players = view.players, inbox = inbox})
    return key and "open " .. key or what or (Game.interaction(world, me, view.players))
end

local function hints()
    labels = {}
    hud:present(view, 0)
    return " " .. table.concat(labels, " ") .. " "
end

-- "scene" names what is there, "f" and "e" the expected actions, and "hint" what the screen has to say about them.
local function check(name, scene, f, e, hint)
    me.x, me.z, me.yaw, me.state.floor, me.state.duty, me.state.carry, me.state.gear = x, z, -math.pi/2, 0, 6, nil, scene.gear
    other.x, other.z = at(scene.patient and 1.3 or 40, 0.3)
    other.state.ragdoll, other.state.bed = scene.patient, nil
    litter.stage, litter.floor, litter.taken = scene.litter or "car", 0, false
    litter.x, litter.z, litter.yaw = at(scene.far or 1.5, 0)
    litter.yaw = -math.pi/2
    if scene.litter == "push" then me.state.carry = Numbers.loads + 1 end
    world.litters:settle(litter, scene.litter == "push" and me or nil, 9)
    inbox.ground = {}
    if scene.bag then
        local a, b = at(scene.bag, 0)
        inbox.ground.koffer = {id = "suitcase", x = a, z = b, yaw = 0, floor = 0}
    end
    local nearest = world.vehicles.nearest
    if scene.car then world.vehicles.nearest = function() return {id = 99, spec = {name = "Wagen"}}, 1 end end
    local did, used, shown = press("F"), press("E"), hints()
    world.vehicles.nearest = nearest
    assert(did == f, ("%s: F is %s"):format(name, tostring(did)))
    if e then assert(used == e, ("%s: E is %s"):format(name, tostring(used))) end
    assert(not hint and not shown:find("·", 1, true) or hint and shown:find(hint, 1, true), name .. ":" .. shown)
end

local full = {left = "sports", right = "coffee"}
local lift = "app econ lift koffer"
check("a stretcher in the hands", {litter = "push", bag = 1, patient = true, car = true}, "take", "park", "E   ·   Trage abstellen")
check("somebody hurt first", {patient = true, bag = 1, car = true}, "app aid look 2", nil, "F   ·   Erste Hilfe")
check("somebody hurt with full hands", {patient = true, bag = 1, gear = full}, "app aid look 2", nil, "F   ·   Erste Hilfe")
check("the bag before the car", {bag = 1, car = true}, lift, "open koffer", "E Öffnen   ·   F Aufheben")
check("the car with full hands", {bag = 1, car = true, gear = full}, "ride", nil, "F   ·   Einsteigen")
check("the bag with full hands", {bag = 1, gear = full}, lift, "open koffer", "Hände voll")
check("the car alone", {car = true}, "ride", nil, "F   ·   Einsteigen")
check("nothing", {}, "take")
check("a stretcher", {litter = "free"}, "take", "push", "E   ·   Trage schieben")
check("a stretcher with full hands", {litter = "free", gear = full}, "take", "push", "Trage schieben   ·   Hände voll")
check("the bag closer than the stretcher", {litter = "free", far = 1.9, bag = 0.5}, lift, "open koffer", "E Öffnen   ·   F Aufheben")

-- Work under way comes before everything else, and cuffed hands help nobody.
inbox.aid = {measure = {doing = "Du hilfst", seconds = 4}, from = clock.now()}
check("first aid under way", {patient = true, bag = 1, car = true}, "cancel", nil, "F   ·   Abbrechen")
inbox.aid = nil
inbox.police = require("games.linden.police.inbox").new()
inbox.police.task = {title = "aid", seconds = 8, at = clock.now()}
check("the police at work", {patient = true, bag = 1, car = true}, "app police stop", nil, "F   Abbrechen")
inbox.police.task = nil
me.state.cuffs = 1
check("somebody hurt in front of cuffed hands", {patient = true}, "take")
me.state.cuffs, inbox.police = nil, nil

-- Beside the stretcher in the ambulance E examines, because F opens the door.
check("the attendant", {}, "take")
litter.stage, litter.taken, other.state.bed, other.state.influence = "car", true, Numbers.beds + 1, Hurt.index
world.litters:settle(litter, nil, 9)
me.state.car, me.state.seat, me.state.sitting = car.id, 3, true
me.x, me.z = Chassis.point(car, -0.8, 1.785)
other.x, other.z = litter.x, litter.z
assert(press("F") == "ride" and press("E") == "app aid look 2" and hints():find("E   ·   Erste Hilfe", 1, true))
me.state.car, me.state.seat, me.state.sitting = nil, nil, false

-- On the stretcher there is only the back. Neither the key nor the menu offers another way to lie.
local state = other.state
assert(not Postures.kind(state) and not Postures.take(world, other, 34) and not state.pose)
me, view.me = other, other
pressed, sent = key.space, nil
controls({yaw = 0, orbit = function() end}, 1/60, function(action) sent = sent or action end, me, inbox, view)
assert(sent == "jump" and not Game.action(world, other, view.players, "jump"))
assert(Poses.view(other).refuse(other, 1, 1, nil, world) == "Auf der Trage liegst du auf dem Rücken")
input, window.focused = original, focused
