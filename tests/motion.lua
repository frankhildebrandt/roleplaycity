local Actors = require("engine.client.actors")
local Camera = require("engine.client.camera")
local Style = require("games.linden.client")
local Game = require("games.linden")
local Gait = require("games.linden.character.gait")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Stature = require("games.linden.character.stature")

local function profile(body, height)
    local draft = Look.neutral()
    draft.body, draft.height = body, height
    return Look.encode(draft)
end

-- Measure the resulting skeleton in world coordinates, not just the requested IK targets.
local function contacts(pose, speed, side)
    local gait = Gait.new(pose)
    local ankle, ball = "foot_" .. side, "ball_" .. side
    local ax, _, az = pose:pivot(ankle)
    local bx, _, bz = pose:pivot(ball)
    local heel, toe, lift = nil, nil, 0
    local knee = "calf_" .. side
    local previousY, previousZ
    local function planted(origin, x, y, z)
        assert(math.abs(y) < 0.003, "Sole above or below ground during contact")
        if not origin then return {x, z} end
        assert(math.abs(x - origin[1]) < 0.003 and math.abs(z - origin[2]) < 0.003, "Foot slipped")
        return origin
    end
    for frame = 0, 239 do
        local phase = frame / 240
        gait.phase = (phase + (side == "l" and 0 or 0.5)) % 1
        local height = gait:apply(speed, 0, 0, 0)
        local _, y, z = pose:point(knee, pose:pivot(knee))
        y = y + height
        if previousY then
            assert((y - previousY)^2 + (z - previousZ)^2 < 0.025^2, "Knee snapped at full extension")
        end
        previousY, previousZ = y, z
        local hx, hy, hz = pose:point(ankle, ax, 0, az + 0.052)
        local tx, ty, tz = pose:point(ball, bx, 0, bz)
        local sole = math.min(hy, ty) + height
        assert(sole > -0.003, "Foot through ground")
        lift = math.max(lift, sole)
        if phase < gait.contact * 0.5 then
            heel = planted(heel, hx, hy + height, hz - phase * gait.stride)
        elseif phase <= gait.contact then
            toe = planted(toe, tx, ty + height, tz - phase * gait.stride)
        end
    end
    assert(heel and toe and lift > 0.05, "Incomplete stride")
end

local function character(pose, body)
    local motion = Motion.new(pose, body)
    local player, guest = Game.spawn(body, "Anne"), Game.spawn(3, "Jo")
    player.state.look, guest.state.look = profile(body, 5), profile(1, 9)
    local camera, avatar = Camera.new(), {motion = motion}
    local world = {trace = function() return 1 end, height = function() return 0 end}
    camera.first = true
    local function view(time)
        motion:apply(player, time)
        camera:place(world, Style.viewpoint(camera, player, avatar))
        assert(camera.eye.z == motion.z and camera.eye.y == motion.eyeY)
    end
    local function height(joint)
        local _, y = pose:point(joint, pose:pivot(joint))
        return y + motion.offset
    end
    player.yaw, player.x, player.z = 0, 0, 0
    view(1)
    assert(motion.jaw == 0 and motion.blink < 0.2)
    assert(height("index_03_l") < height("hand_l"))
    player.state.wave, player.level, player.yaw = 1, 0.14, 0.68
    view(1.04)
    assert(motion.jaw > 0.4 and motion.smile > 0.65 and motion.brow > 0.3)
    assert(height("index_03_l") > height("eye_l") and math.abs(motion.roll) > 0.025)
    local function across(joint)
        return pose:point(joint, pose:pivot(joint))
    end
    assert(across("index_01_l") - across("pinky_01_l") > 0.045, "Palm turned away during the wave")
    local jaw = motion.jaw
    player.state.wave, player.level, player.state.sitting, player.z = 0, 0, true, 0.36
    view(1.08)
    assert(motion.jaw > 0 and motion.jaw < jaw, "Speech should decay smoothly")
    assert(motion.offset > -0.15 and motion.offset < 0, "Abrupt seat transition")
    assert(motion.z > 0 and motion.z < player.z and player.z == 0.36, "Seat transition changed actor coordinates")
    assert(camera.eye.y < motion.height and camera.eye.y > motion.height - 0.05)
    assert(math.abs(math.sin(camera.yaw)) < 0.1, "Camera jumped to seated heading")
    camera:look(0.17, 0, 0)
    for frame = 1, 90 do view(1.08 + frame / 60) end
    assert(math.abs(camera.eye.y - Motion.eyeHeight(body, true)) < 0.001)
    assert(math.abs(math.sin(camera.yaw + player.yaw - 0.17)) < 0.001, "Seat turn lost mouse input")
    assert(motion.jaw < 0.001, "Mouth did not close")
    assert(motion.z == player.z)
    -- Hold the head still to isolate the spring from the idle glances.
    for _ = 1, 60 do motion:hair(player.yaw, 1/60, 0) end
    assert(math.abs(motion.tip) < 0.001 and math.abs(motion.roll) < 0.001, "Hair did not settle")
    assert(height("middle_03_l") > height("thigh_l") + 0.04 and height("hand_l") < 0.74)
    assert(height("middle_03_r") > height("thigh_r") + 0.04 and height("hand_r") < 0.74)

    player.yaw, guest.x, guest.z, guest.level = 0, -1.6, -2.4, 0.15
    local actors = {player, guest}
    motion:apply(player, 4, actors, world)
    assert(motion.face.yaw > 0.2 and motion.face.pitch > 0.02, "Did not face the speaker")
    world.trace = function() return 0.45 end
    motion:apply(player, 5, actors, world)
    assert(math.abs(motion.face.yaw) < 0.06, "Following someone through a wall")
    motion:apply(player, 0.11 - player.id * 1.73)
    assert(motion.blink > 0.99)
end

-- The same world distance should advance a shorter stride further through its cycle.
local function stature(pose, body, height)
    local motion = Motion.new(pose, body, height)
    local player = Game.spawn(1, "Anne")
    player.state.look = profile(body, height)
    player.speed, player.distance = 3.25, 0
    motion:apply(player, 0)
    local scale = Stature.scale(body, height)
    assert(motion.scale == scale and motion.eyeY == Stature.eyeHeight(body, false, height))
    local x, _, z = pose:pivot("foot_l")
    local function heel()
        local _, y, foot = pose:point("foot_l", x, 0, z + 0.052)
        assert(math.abs(y * scale + motion.offset) < 0.003, "Heel above ground")
        return foot * scale - player.distance
    end
    local start = heel()
    for frame = 1, 5 do
        player.distance = frame * 0.045
        motion:apply(player, frame / 72)
        assert(math.abs(heel() - start) < 0.003, "Scaled stride slipped")
    end
    player.state.sitting, player.speed = true, 0
    motion:apply(player, 1)
    assert(math.abs(motion.eyeY - Stature.eyeHeight(body, true, height)) < 0.0001)
    local pelvis = 0.47 + Stature.seatDrop(body, 1)
    assert(math.abs(scale * pelvis + motion.offset - 0.47) < 0.0001, "Floating above seat")
end

-- Verify the phone tracks the ear across strides and that both hands meet the tablet.
local function holding(pose, body)
    local motion, player = Motion.new(pose, body, 5), Game.spawn(1, "Jo")
    local function point(joint) return pose:point(joint, pose:pivot(joint)) end
    player.state.device = 1
    motion:apply(player, 0)
    local _, hand, front = point("hand_r")
    local _, resting = point("hand_l")
    assert(motion.face.pitch < -0.25 and hand - resting > 0.21 and front < -0.25)
    player.state.device, player.state.sitting = 2, true
    motion:apply(player, 1)
    local x, y, z = point("middle_01_l")
    local a, b, c = point("middle_01_r")
    assert(math.abs(y - b) < 0.012 and math.abs(z - c) < 0.012 and math.abs(a - x - 0.28) < 0.012)
    player.state.device, player.state.sitting, player.speed = 3, false, 5.8
    for frame = 0, 60 do
        player.distance = frame * player.speed / 60
        motion:apply(player, 2 + frame / 60)
        local mx, my, mz = pose:point("hand_r", unpack(motion.hold.mount, 1, 3))
        local hx, hy, hz = point("head")
        local distance = math.sqrt((mx-hx)^2 + (my-hy)^2 + (mz-hz)^2)
        assert(distance > 0.075 and distance < 0.115 and mx > hx, "Lost handset while running")
    end
    player.state.device, player.speed = nil, 0
    motion:apply(player, 3.03)
    assert(motion.hold.amount > 0 and motion.hold.amount < 1)
    motion:apply(player, 4)
    local _, down = point("hand_r")
    assert(motion.hold.amount == 0 and math.abs(down - resting) < 0.03)
end

for i, name in ipairs({"male", "female"}) do
    local rig = Rig.new("assets/characters/" .. name .. ".glb")
    for height = 1, Look.limits.height do stature(rig:pose(), i, height) end
    for _, side in ipairs({"l", "r"}) do
        for _, speed in ipairs({1.35, 3.25, 4.5, 5.8}) do contacts(rig:pose(), speed, side) end
    end
    character(rig:pose(), i)
    holding(rig:pose(), i)
end

local actors, player = Actors.new(Style.snap), Game.spawn(1, "Jo")
actors:update({player}, 1/60)
local start = player.z
player.speed, player.z = 3.25, start - 0.5
for _ = 1, 6 do actors:update({player}, 1/60) end
local actor = actors.visible[1]
assert(math.abs(actor.distance - (start - actor.z)) < 0.00001)
local traveled = actor.distance
player.z = 22
actors:update({player}, 1/60)
assert(actor.distance == traveled, "Teleport added a stride")
