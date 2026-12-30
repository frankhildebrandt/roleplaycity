local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")
local base = {id = 1, x = 0, z = 0, yaw = 0, speed = 0}

local function seated(change)
    local look = Look.neutral()
    look.trousers = 8
    for key, value in pairs(change) do look[key] = value end
    local avatar = Avatar.new()
    avatar:animate(setmetatable({state = {look = Look.encode(look), walk = 1, wave = 0, sitting = true}}, {__index = base}), 1)
    local pose = avatar.pose
    local function joint(name) return {pose:point(name, pose:pivot(name))} end
    return avatar.motion.gait.crossed, joint("calf_l"), joint("calf_r"), joint("foot_l"), joint("foot_r")
end

-- The right knee rests above and past the left one on both figures. The left foot stays on the ground.
local function pose()
    for body = 1, 2 do
        for height = 1, 9, 4 do
            local crossed, left, right, sole, foot = seated({body = body, height = height, skirt = 2})
            assert(crossed == 1 and right[2] > left[2] + 0.08 and right[1] < left[1] - 0.02)
            assert(foot[2] > sole[2] + 0.10 and foot[1] < sole[1])
            assert(seated({body = body, height = height, skirt = 17}) == 0)
            assert(seated({body = body, height = height}) == 0)
        end
        assert(seated({body = body, dress = 12}) == 1 and seated({body = body, dress = 9}) == 0)
    end
end

pose()
