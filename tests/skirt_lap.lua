local Avatar = require("games.linden.avatar")
local Look = require("games.linden.character.look")

-- Check the low point of a relaxed, slouched hand at the end of an exhale.
local function height(look, cut, state)
    look.skirt = cut
    state.look, state.walk, state.wave, state.legPose = Look.encode(look), 2, 0, 2
    local avatar = Avatar.new()
    avatar:animate({id = 1, x = 0, z = 0, yaw = 0, speed = 0, state = state}, 4)
    local pose = avatar.pose
    local function y(joint)
        local _, value = pose:point(joint, pose:pivot(joint))
        return value
    end
    return math.min(y("pinky_03_l") - y("calf_l"), y("pinky_03_r") - y("calf_r"))
end

-- Only visible gathered trousers lift the hands. A different outer layer, driver pose or standing pose overrides them.
local function trousers(look)
    local function rest(cut, state, skirt)
        look.bottom = cut
        return height(look, skirt or 1, state)
    end
    local seat = {sitting = true}
    local before = rest(34, seat)
    for _, cut in ipairs({12, 55, 63}) do
        local lift = rest(cut, seat) - before
        assert(lift > 0.008 and lift < 0.080, "Seated hand missed trousers " .. cut .. " by " .. lift)
        assert(rest(cut, {}) == rest(34, {}))
        assert(rest(cut, {sitting = true, car = 1}) == rest(34, {sitting = true, car = 1}))
        assert(rest(cut, seat, 7) == rest(34, seat, 7))
    end
    look.bottom = 1
end

for body = 1, 2 do
    for _, build in ipairs({5, 9}) do
        local look = Look.neutral()
        look.body, look.build, look.fitness = body, build, build == 9 and 1 or 4
        look.top, look.trousers, look.stockings = 30, 8, 22
        trousers(look)
        local plain = height(look, 10, {sitting = true})
        for _, cut in ipairs({7, 16, 22}) do
            local raised = height(look, cut, {sitting = true})
            assert(raised > 0.080 and raised < 0.125 and raised > plain + 0.008, "Resting hand missed the folds")
        end
        for _, state in ipairs({{}, {sitting = true, car = 1}, {sitting = true, device = 2}}) do
            assert(math.abs(height(look, 16, state) - height(look, 10, state)) < 1e-5)
        end
        look.dress = 3
        assert(height(look, 16, {sitting = true}) == height(look, 1, {sitting = true}))
    end
end
