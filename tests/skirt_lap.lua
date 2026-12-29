local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")

-- Check the low point of a relaxed, slouched hand at the end of an exhale.
local function height(look, cut, state)
    look.skirt = cut
    state.look, state.walk, state.wave = Look.encode(look), 2, 0
    local avatar = Avatar.new()
    avatar:animate({id = 1, x = 0, z = 0, yaw = 0, speed = 0, state = state}, 4)
    local pose = avatar.pose
    local function y(joint)
        local _, value = pose:point(joint, pose:pivot(joint))
        return value
    end
    return math.min(y("pinky_03_l") - y("calf_l"), y("pinky_03_r") - y("calf_r"))
end

for body = 1, 2 do
    for _, build in ipairs({5, 9}) do
        local look = Look.neutral()
        look.body, look.build, look.fitness = body, build, build == 9 and 1 or 4
        look.top, look.trousers, look.stockings = 30, 8, 22
        local plain = height(look, 10, {sitting = true})
        for _, cut in ipairs({7, 16, 22}) do
            local raised = height(look, cut, {sitting = true})
            assert(raised > 0.145 and raised < 0.215 and raised > plain + 0.008, "Resting hand missed the folds")
        end
        for _, state in ipairs({{}, {sitting = true, car = 1}, {sitting = true, device = 2}}) do
            assert(math.abs(height(look, 16, state) - height(look, 10, state)) < 1e-5)
        end
        look.dress = 3
        assert(height(look, 16, {sitting = true}) == height(look, 1, {sitting = true}))
    end
end
