local Control = require("games.linden.combat.control")
local held, clicks, time, sent = {}, {}, 10, {}
local originals = {input.mouse, input.clicked, clock.now}
input.mouse = function(i) return held[i] or false end
input.clicked = function(i) return clicks[i] or false end
clock.now = function() return time end
local camera = {yaw = 0.5, pitch = 0.1, height = 1.64, first = false}
local me = {state = {}}

local function frame(dt)
    time = time + (dt or 1 / 60)
    sent = {}
    Control.update(camera, me, function(message) sent[#sent+1] = message end)
    clicks = {}
    return unpack(sent)
end

-- Without a drawn weapon the mouse keeps its old meaning.
held[1], clicks[0] = true, true
assert(not frame())
me.state.weapon = 4
assert(frame() == "app arm aim -500 -100" and #sent == 1)

-- A steady aim is only renewed, a moving one is sent at most twenty times a second.
local count = 0
for _ = 1, 60 do if frame() then count = count + 1 end end
assert(count == 2, count)
for _ = 1, 60 do
    camera.yaw = (camera.yaw + 0.05) % (2 * math.pi)
    if frame() then count = count + 1 end
end
assert(count > 14 and count <= 22, count)

-- A pistol only fires when the server has raised it. The line passes beside the shoulder or through the eyes.
camera.yaw, camera.side, me.state.aim, clicks[0] = 6.0, 0.42, nil, true
frame(1)
assert(#sent == 1)
me.state.aim, clicks[0] = 0, true
frame()
assert(sent[#sent] == "app arm strike 283 -100 42 142", sent[#sent])
camera.inside, clicks[0] = true, true
frame()
assert(sent[#sent] == "app arm strike 283 -100 0 164")
held[1] = false
assert(frame() == "app arm lower" and not frame())

-- A club strikes at once.
me.state.weapon, me.state.aim, clicks[0] = 2, nil, true
assert(frame():match("^app arm strike"))

-- The view slides over the shoulder for a pistol and returns.
camera.side = nil
for i = 1, 60 do Control.shoulder(camera, {weapon = 4, aim = 0}, i / 60) end
assert(math.abs(camera.side - 0.42) < 0.01)
for i = 61, 120 do Control.shoulder(camera, {weapon = 4}, i / 60) end
assert(not camera.side)
for i = 121, 150 do Control.shoulder(camera, {weapon = 2, aim = 0}, i / 60) end
assert(not camera.side)

-- Whoever gets into a car with a raised pistol does not keep the shifted view on the drive.
local driver, avatar = {x = 0, z = 0, state = {weapon = 4, aim = 0}}, {motion = {yaw = 0, eyeY = 1.64, ground = 0}}
local ride = {yaw = 0, pitch = 0}
local function watch()
    for _ = 1, 60 do
        time = time + 1 / 60
        require("games.linden.client").viewpoint(ride, driver, avatar)
    end
end
watch()
assert(ride.side > 0.4)
driver.state = {car = 1, sitting = true}
watch()
assert(not ride.side)
input.mouse, input.clicked, clock.now = unpack(originals)
