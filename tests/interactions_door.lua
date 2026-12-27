local Acts = require("games.linden.activities")
local Interactions = require("games.linden.character.interactions")
local abs = math.abs

-- Facing a rotated doorway, a sliding panel reverses the reaching arm when its travel changes sign.
local function handles()
    local door = {x = 2, z = 4, w = 1.216, cos = 0, sin = 1, travel = 1.29}
    local x, z = Interactions.handle(door)
    assert(x == 2 and z > 4.45 and z < 4.52)
    local player = {x = 2.5, z = 4, yaw = math.pi / 2, state = {wave = 0}}
    Acts.door(player, door)
    assert(player.state.activity == 1, "Left handle selected the wrong arm")
    Acts.tick(player, Interactions.duration[1])
    door.travel = -1.29
    assert(abs(select(2, Interactions.handle(door)) + z - 8) < 0.001)
    Acts.door(player, door)
    assert(player.state.activity == 2, "Right handle selected the wrong arm")
    door.travel, door.single = nil, true
    assert(abs(select(2, Interactions.handle(door)) - 3.60) < 0.03)
    door.single = false
    assert(select(2, Interactions.handle(door)) == 4)
end
handles()

-- The palm approaches open, closes and dips, then returns to the walking layer.
return function(actor, body, height, sign)
    local id = sign < 0 and 1 or 2
    local side, free = sign < 0 and "l" or "r", sign > 0 and "l" or "r"
    local hand, finger, eye = "hand_" .. side, "middle_01_" .. side, "eye_" .. side
    local f = actor(body, height, id)
    local function sample(t)
        f:frame(t)
        local x, y, front = f:near(finger)
        return x * sign, y, front, f:distance(hand, "middle_03_" .. side), f:distance(finger, "thumb_03_" .. side)
    end
    local _, _, _, fingers, thumb = sample(0.23)
    local x, y, z, open, curled = sample(0.30)
    assert(thumb - curled > 0.005 and abs(fingers - open) < 0.005, "Thumb did not lead the grip")
    assert(x > 0.10 and y > 1.02 and y < 1.34 and z > 0.46, "Missed the door handle")
    assert(select(3, f:near("hand_" .. free)) < 0.18, "Raised both hands at the door")
    local _, down, pushed, grip = sample(0.48)
    assert(y - down > 0.035 and pushed - z > 0.015 and open - grip > 0.02, "Missing press or grip")
    assert(select(3, sample(0.86)) < 0.20, "Hand did not withdraw")

    for _, speed in ipairs({1.55, 3.25, 5.8, 7.6}) do
        f = actor(body, height, id)
        f.player.speed, f.player.state.walk = speed, 6
        local px, py, pz
        for i = 0, 17 do
            f:frame(i / 60)
            local a, b, c = f:near(finger)
            if px then assert((a-px)^2 + (b-py)^2 + (c-pz)^2 < 0.11^2, "Stride jolted the reaching hand") end
            px, py, pz = a, b, c
        end
        local lateral, level, forward = sample(0.30)
        assert(lateral > 0.08 and level > 0.98 and level < 1.38 and forward > 0.42, "Stride deflected the arm")
        for i = 19, 28 do f:frame(i / 60) end
        local handX, pressed, _, closed = sample(29 / 60)
        assert(handX > 0.06 and level - pressed > 0.015 and closed < 0.15, "Stride interrupted the grip")
    end

    f = actor(body, height, id)
    f:frame(0.30, nil, {nearDoor = function() return {x = sign * 0.12, z = -0.40} end})
    local a, _, b = f:near(finger)
    assert(abs(a * sign - 0.12) < 0.05 and abs(b - 0.40) < 0.05, "Elbow did not fold at a nearby door")
    assert(f:alignment(eye, finger, eye, 0, 0, 1) > 0.99, "Gaze missed the grip")
end
