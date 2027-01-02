-- How far the arms of a test figure travel, for checks that no gesture jumps.
local max, sqrt = math.max, math.sqrt
local Ways = {arms = {"upperarm_l", "lowerarm_l", "hand_l", "middle_03_l", "upperarm_r", "lowerarm_r", "hand_r", "middle_03_r"}}

function Ways.begin(figure, emote)
    figure.player.state.wave, figure.player.state.emote = 2, emote
    return figure
end

function Ways.spots(figure, joints)
    local list = {}
    for i, joint in ipairs(joints) do list[i] = {figure:near(joint)} end
    return list
end

-- Largest distance between two lists of joint positions.
function Ways.apart(a, b)
    local worst = 0
    for i = 1, #a do
        worst = max(worst, sqrt((a[i][1] - b[i][1])^2 + (a[i][2] - b[i][2])^2 + (a[i][3] - b[i][3])^2))
    end
    return worst
end

-- Largest way of an arm joint between two frames.
function Ways.pace(figure, seconds)
    local before, worst = Ways.spots(figure, Ways.arms), 0
    for _ = 1, seconds * 60 do
        local now = Ways.spots(figure:run(1 / 60), Ways.arms)
        worst, before = max(worst, Ways.apart(now, before)), now
    end
    return worst
end

return Ways
