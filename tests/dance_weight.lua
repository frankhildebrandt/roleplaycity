local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")
local Styles = require("games.linden.character.animation.dances")
local max, min = math.max, math.min
local dt, first = 1 / 60, 50

-- Dances that sink or rise on both feet, and dances still waiting for steps of their own.
local both = {
    ["Seidenwelle"] = true, ["Tiefschwung"] = true, ["Kniebogen"] = true, ["Tiefwelle"] = true, ["Tiefhalt"] = true,
    ["Aufstieg"] = true, ["Tiefblick"] = true, ["Gleitbogen"] = true, ["Kniegang"] = true, ["Kniepuls"] = true,
    ["Tiefpuls"] = true, ["Spiegelpose"] = true, ["Spitzenstand"] = true, ["Schlusspose"] = true, ["Bodenwelle"] = true,
}

-- Shares of the body mass, each at the joint nearest to it.
local masses = {
    pelvis = 0.16, spine_03 = 0.30, head = 0.08, lowerarm_l = 0.05, lowerarm_r = 0.05, thigh_l = 0.06, thigh_r = 0.06,
    calf_l = 0.07, calf_r = 0.07, foot_l = 0.05, foot_r = 0.05,
}

local function middle(f, side)
    local ax, _, az = f:near("foot_" .. side)
    local bx, _, bz = f:near("ball_" .. side)
    return (ax + bx) / 2, (az + bz) / 2
end

-- Share of the weight on the right foot, zero if the left one carries all of it.
local function share(f)
    local left, right = f.motion.gait.feet[1].planted, f.motion.gait.feet[2].planted
    if left ~= right then return left and 0 or 1 end
    local x, z = 0, 0
    for joint, part in pairs(masses) do
        local px, _, pz = f:near(joint)
        x, z = x + part * px, z + part * pz
    end
    local ax, az = middle(f, "l")
    local bx, bz = middle(f, "r")
    local u, v = bx - ax, bz - az
    return max(0, min(1, ((x - ax) * u + (z - az) * v) / (u * u + v * v)))
end

-- Watch one settled loop. The weight has to arrive on each foot, and a leg that carries it stands on the whole sole.
local function watch(body, dance)
    local look = Look.neutral()
    look.body = body
    local f = Figure.new(body, {}, nil, 5, nil, look):run(0.5, 30)
    f.player.state.emote, f.player.state.wave = dance.id, 2
    f:run(dance.period + 1)
    local frames, most, tiptoe = math.floor(dance.period / dt + 0.5), {0, 0}, 0
    for _ = 1, frames do
        f:step(dt)
        local right = share(f)
        for i, weight in ipairs({1 - right, right}) do
            most[i] = max(most[i], weight)
            if weight > 0.6 and f.motion.gait.feet[i].pitch < -0.20 then tiptoe = tiptoe + 1 / frames end
        end
    end
    local label = ("%s, body %d"):format(dance.label, body)
    assert(min(most[1], most[2]) > 0.9, ("%s: only %.2f of the weight arrives"):format(label, min(most[1], most[2])))
    assert(tiptoe < 0.05, ("%s: a raised heel carries the weight for %.2f of the loop"):format(label, tiptoe))
end

for _, style in ipairs(Styles) do
    for _, dance in ipairs(style) do
        if dance.id >= first and not dance.pole and not both[dance.label] then
            for body = 1, 2 do watch(body, dance) end
        end
    end
end
