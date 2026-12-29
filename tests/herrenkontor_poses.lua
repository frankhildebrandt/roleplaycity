local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")

local joints = {
    "pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head",
    "clavicle_l", "upperarm_l", "lowerarm_l", "hand_l", "thigh_l",
    "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r", "thigh_r",
    "calf_l", "calf_r", "foot_l", "foot_r",
}

-- Recover the four rows of each local skinning matrix from its transformed basis vectors.
local function sample(actor)
    io.write(actor.body)
    for _, joint in ipairs(joints) do
        local x, y, z = actor.pose:point(joint, 0, 0, 0)
        local function row(a, b, c)
            local u, v, w = actor.pose:point(joint, a, b, c)
            io.write((" %.8f %.8f %.8f"):format(u - x, v - y, w - z))
        end
        row(1, 0, 0)
        row(0, 1, 0)
        row(0, 0, 1)
        io.write((" %.8f %.8f %.8f"):format(x, y, z))
    end
    io.write("\n")
end

-- Keep the transition frames as well as the settled gestures and the two ends of the stride.
print(table.concat(joints, " "))
for body = 1, 2 do
    local look = Look.neutral()
    look.body, look.outfit, look.top, look.vest = body, 8, 84, 16
    local state = {look = Look.encode(look)}
    local actor = Figure.new(body, state, nil, look.height, nil, look):run(1)
    for _, speed in ipairs({1.45, 3.25, 5.8, 7.6}) do
        actor.player.speed = speed
        actor:run(0.5)
        local stride = actor.motion.gait.length * actor.motion.scale / speed
        for _ = 1, 10 do
            actor:step(stride / 10)
            sample(actor)
        end
    end
    actor.player.speed = 0
    for _, action in ipairs({{"wave", 2}, {"carry", 1}, {"device", 1}, {"sitting", true}}) do
        local key, value = unpack(action)
        state[key] = value
        for _ = 1, 10 do sample(actor:run(0.1)) end
        state[key] = key == "wave" and 0 or nil
        actor:run(0.5)
    end
end
