require("tests.sound_mixer")

local setup = require("tests.sound_scene")
local Options = require("games.linden.settings.options")
local mixer = {events={}, levels={}, clears=0}
function mixer:load(path)
    local name = assert(path:match("^assets/sounds/(%w+).wav$"))
    return name
end
function mixer:clear()
    self.levels, self.clears = {}, self.clears + 1
end
function mixer:play(name, gain, pan, pitch)
    assert(gain > 0 and math.abs(pan) <= 1 and pitch >= 0.5 and pitch <= 2)
    self.events[#self.events+1] = {name=name, gain=gain, pan=pan, pitch=pitch}
end
function mixer:loop(slot, name, gain, pan, pitch)
    assert(slot > 0 and slot <= 51 and gain >= 0 and math.abs(pan) <= 1 and pitch > 0)
    self.levels[slot] = {name=name, gain=gain, pan=pan, pitch=pitch}
end

local sound, client, figure, step = setup(mixer)
local me, motion, world, inbox = figure.player, figure.motion, client.world, client.session.inbox
local function last(name)
    local e = mixer.events[#mixer.events]
    assert(e and e.name:match("^"..name.."%d*$"), (e and e.name or "silence") .. " instead of " .. name)
    return e
end

-- Compare sound onset against actual contacts through changes of speed.
me.x, me.z = -3825, -1230
step(1/60)
assert(#mixer.events == 0 and sound.outside and mixer.levels[3].gain > 0)
local old = {}
for i, foot in ipairs(motion.gait.feet) do old[i] = foot.planted end
local strikes = 0
for _, v in ipairs({1.55,3.8,5.8,3.8,1.55}) do
    me.speed = v
    for _ = 1,60 do
        step(1/60)
        for i, foot in ipairs(motion.gait.feet) do
            if foot.planted and not old[i] then
                strikes = strikes + 1
                local hit = last("sand")
                assert(hit.pan == (i == 1 and -0.10 or 0.10))
            end
            old[i] = foot.planted
        end
        assert(#mixer.events == strikes, #mixer.events .. " vs " .. strikes)
    end
end
assert(strikes >= 9)
me.speed, me.lift = 0, 0.7
step(0.1)
me.lift = 0
for i = 1,18 do step(1/60) end
assert(#mixer.events == strikes+1 and last("sand").pitch == 0.83)
local reset = mixer.clears
me.x, me.z = 0, 0
step(0.1)
assert(mixer.clears > reset and #mixer.events == strikes+1)
local other = {id=2, x=4, z=0, state={}, speed=2}
local avatar = {look={shoes=1}, motion={openAir=true, ground=0, leap={height=0}, gait={feet={{},{}}}}}
client.actors.visible[2], client.scene.avatars[2] = other, avatar
local function strike()
    local foot = avatar.motion.gait.feet[1]
    foot.planted = false
    step(0.12)
    foot.planted = true
    step(0.03)
end
motion.openAir = true
strike()
assert(last("leatherpaving").pan > 0.85)
local level = last("leatherpaving").gain
client.camera.yaw = math.pi
other.state.floor = 2
world.environment.weather[2], world.environment.weather[4] = 0.75, 0.85
strike()
assert(last("wet").pan < -0.85 and last("wet").gain < level * 0.2 and mixer.levels[2].gain > 0)
other.state.floor = 0
avatar.motion.openAir = false
strike()
last("leatherwood")
other.x, other.z = 88, -5
me.x, me.z = 84, -5
step(0.12)
step(0.12)
strike()
last("leathertile")
me.x, me.z, other.x, other.z = 0, 0, 4, 0
step(0.12)
step(0.12)
avatar.look.shoes = 4
strike()
last("softwood")
local count = #mixer.events
for _, key in ipairs({"car", "bed", "sitting", "climb"}) do
    other.state[key] = 1
    strike()
    other.state[key] = nil
end
other.x = 24
strike()
other.x = 4
step(0.12)
assert(count == #mixer.events)

-- A fall is heard once, a swing just before it lands and a shot across the street.
other.state.ragdoll = true
step(0.1)
assert(last("blow").pitch < 1 and #mixer.events == count+1)
step(0.1)
other.state.ragdoll = nil
step(0.1)
other.state.weapon, other.state.activity, other.state.remaining = 2, 6, 0.94
step(0.1)
assert(#mixer.events == count+1)
other.state.remaining = 0.64
step(0.3)
last("swing")
other.state.activity, other.state.remaining = nil, nil
step(0.1)
other.x, other.state.weapon, other.state.activity, other.state.remaining = 40, 4, 6, 0.32
step(0.1)
last("shot")
other.state.remaining = 0.22
step(0.1)
assert(#mixer.events == count+3)
other.state.remaining = 0.32
step(0.1)
assert(#mixer.events == count+4 and last("shot").gain > 0.1)
other.x, other.state.weapon, other.state.activity, other.state.remaining = 4, nil, 7, 0.45
step(0.1)
last("blow")
other.state.activity, other.state.remaining = nil, nil
step(0.1)
other.state.carry = 4
step(0.1)
last("take")
other.state.carry = nil
step(0.1)
last("drop")
client.actors.visible[2] = nil
local door = world.grid:at(0,0).shops[2].door
me.x, me.z = door.x, door.z+1
step(0.1)
assert(not sound.people[2])
world.open[door.id] = true
step(0.1)
last("open")
step(0.1)
world.open[door.id] = nil
step(0.1)
last("close")
local car = world.vehicles.list[1]
me.x, me.z = car.x, car.z
step(0.1)
car.driver = 1
step(0.1)
last("start")
for i=1,10 do step(0.1) end
assert(mixer.levels[4].gain > 0)
car.speed = 16
step(0.14)
assert(mixer.levels[4].gain == 0 and mixer.levels[5].gain > 0 and mixer.levels[6].gain > 0)
car.rpm = 4700
step(0.1)
local high = mixer.levels[5].pitch
car.rpm = 2300
step(0.1)
assert(mixer.levels[5].pitch < high)
car.speed = 14.4
step(0.14)
last("brake")
count = #mixer.events
car.speed = 13
step(0.14)
assert(count == #mixer.events)
car.speed = 3
step(0.14)
last("crash")
local model = car.kind
car.kind, car.speed, car.rpm = 3, 10, 3400
step(0.1)
assert(mixer.levels[4].gain == 0 and mixer.levels[5].name == "electric" and mixer.levels[5].gain > 0)
car.energy = 0
step(0.1)
assert(mixer.levels[5].gain == 0 and mixer.levels[6].gain > 0)
car.energy, car.kind, car.damage = 1, model, 1
step(0.1)
assert(mixer.levels[4].gain == 0 and mixer.levels[5].gain == 0)
car.driver, car.damage = nil, 0
for _, sound in ipairs({{1, "car"}, {0, "car"}, {2}, {3, "crash"}, {0}}) do
    count, car.doors = #mixer.events, sound[1]
    step(0.1)
    assert(#mixer.events == count + (sound[2] and 1 or 0))
    if sound[2] then last(sound[2]) end
end
for i=4,6 do assert(mixer.levels[i].gain == 0) end
-- Thunder follows the flash once, later from farther away.
local climate = world.environment
local calm = climate.weather
climate.weather = {1, 1, 0.36, 1, 1}
local claps, first = #mixer.events, climate.seconds
for _ = 1, 600 do step(0.1) end
local heard = 0
require("games.linden.environment.lightning").thunder(climate, first, climate.seconds, me.x, me.z, function() heard = heard + 1 end)
assert(heard >= 8 and #mixer.events - claps == heard, #mixer.events - claps .. " claps, expected " .. heard)
assert(mixer.events[#mixer.events].name == "thunder" or mixer.events[#mixer.events].name == "crack")
climate.weather = calm
-- The security alarm sounds once per trigger, and only near the terminal.
local Scanner = require("games.linden.klint.airport.scanner")
local alarm = {tick = 0, dt = 1/60, world = world}
local function alarms()
    local n = 0
    for _, event in ipairs(mixer.events) do if event.name == "alarm" then n = n + 1 end end
    return n
end
local homeX, homeZ = me.x, me.z
for _, near in ipairs({false, true}) do
    if near then me.x, me.z = Scanner.x, Scanner.z + 3 end
    step(0.1)
    Scanner.trigger(alarm)
    for _ = 1, 5 do step(0.1) end
    assert(alarms() == (near and 1 or 0))
    alarm.tick = alarm.tick + 300
    Scanner.expire(alarm)
    assert(not Scanner.active(world))
    step(0.1)
end
-- A bike lift clicks once and hums until it has arrived.
local Hoists = require("games.linden.klint.motors.highside.hoists")
local hoist = Hoists[1]
local function hum() return mixer.levels[51] and mixer.levels[51].gain or 0 end
me.x, me.z = hoist.switch.x + 1, hoist.switch.z
step(0.1)
Hoists.advance(world, 0)
step(0.1)
local clicks = #mixer.events
assert(hum() == 0)
Hoists.toggle(world, hoist)
Hoists.advance(world, 1)
step(0.1)
assert(hum() > 0 and mixer.levels[51].name == "electric" and mixer.events[clicks + 1].name == "tap")
Hoists.advance(world, 1 + Hoists.travel)
step(0.1)
assert(hum() == 0 and #mixer.events == clicks + 1)
Hoists.toggle(world, hoist)
world.hoists = nil
me.x, me.z = homeX, homeZ
step(0.1)
client.editor.active, client.editor.inventory = true, {}
step(0.1)
last("bag")
assert(not next(mixer.levels))
for _, pair in ipairs({{"bought", "coins"}, {"started", "cap"}, {"moved", "bag"}}) do
    inbox.economy = {status=pair[1]}
    step(0.1)
    last(pair[2])
    count = #mixer.events
    step(0.1)
    assert(#mixer.events == count)
end
client.editor.active, client.editor.inventory = false, nil
step(0.1)
last("zip")
local hud = client.hud
inbox.alert = {number="123456", app="thread"}
step(0.1)
last("ping")
hud:chime("wecker")
step(0.1)
last("wecker")
count = #mixer.events
inbox.call = {state="incoming"}
inbox.alert = {number="123456", app="call"}
step(0.1)
assert(mixer.levels[50].name == "ringklassik" and mixer.levels[50].gain > 0)
hud.memory:set("ring", "kai")
step(0.1)
assert(mixer.levels[50].name == "ringkai")
hud.notifications = false
step(0.1)
assert(mixer.levels[50].gain == 0)
hud.notifications = true
step(0.1)
inbox.call.state = "live"
step(0.1)
assert(mixer.levels[50].gain == 0 and #mixer.events == count)
inbox.call = nil
inbox.credit = {amount=1}
step(0.1)
last("coins")
local options = Options.read()
options.volume = 1
sound:configure(options)
assert(not sound.enabled and not next(mixer.levels))
reset = mixer.clears
sound:configure(options)
step(0.1)
assert(mixer.clears == reset)
options.volume, options.ambience = 9, 1
sound:configure(options)
step(0.1)
assert(sound.enabled and not mixer.levels[1] and not mixer.levels[2])
sound:update(client,nil,figure.time)
assert(not sound.listener and not next(mixer.levels))
print("SFX", strikes, "contacts match walk/run/sprint, landing, distance, occlusion, doors, car, inventory")

if arg[3] then require("tests.sound_demo")(arg[3]) end
