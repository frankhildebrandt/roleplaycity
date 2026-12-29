local Figure = require("tests.animation_figure")
local Swim = require("games.linden.diving.pose")
local Water = require("games.linden.island.water")
local waves = require("games.linden.diving.waves")
local sites = require("games.linden.places.dives")
local climate = require("games.linden.environment").preview(14)
local world = {environment = climate}
local abs, min, max = math.abs, math.min, math.max

-- Measure the final joints, including the hand path, the opposing kicks and the return to standing.
for body = 1, 2 do
    local f = Figure.new(body, {air = 1, depth = 0})
    local p, m = f.player, f.motion
    local function step(frames)
        for _ = 1, frames do
            f:step(1/60)
            m.ground = Water.sea - 1.2
            Swim.apply(m, p, f.time, world)
            f.ground = m.ground
        end
    end
    p.x, p.z = sites[1].dive.x, sites[1].dive.z
    step(1)
    local _, eye = f:at("eye_l")
    assert(abs(eye - Water.sea - waves(m.eyeX, m.eyeZ, climate) - 0.185) < 0.04)
    local _, hip = f:at("pelvis")
    assert(eye - hip > 0.57)
    p.speed = 1.4
    step(45)
    local wide, reach, low = 0, 0, 9
    for _ = 1, 100 do
        step(1)
        local x, _, front = f:near("hand_r")
        wide, reach, low = max(wide,x), max(reach,front), min(low,front)
    end
    assert(wide > 0.43 and reach > 0.86 and reach-low > 0.32)
    p.state.depth, p.state.tank = 2.4, 1
    step(45)
    local down, up = 0, 0
    for _ = 1, 90 do
        step(1)
        local _, left, back = f:at("foot_l")
        local _, right = f:at("foot_r")
        local _, y, z = f:at("eye_l")
        assert(abs(y-Water.sea+2.4) < 0.04 and back-z > 1.35)
        down, up = min(down,left-right), max(up,left-right)
    end
    assert(down < -0.24 and up > 0.24)
    p.speed = 0
    step(40)
    for i = 1, 60 do
        step(1)
        local left, y = f:near("foot_l")
        local right, v = f:near("foot_r")
        assert(right-left > 0.22 and right-left < 0.38 and math.abs(y-v) < 0.34)
    end
    p.state.stroke = 1
    step(30)
    local _, head = f:at("eye_l")
    local _, feet = f:at("foot_r")
    assert(head < feet)
    p.speed, p.state.depth, p.state.tank, p.state.stroke = 0, nil, nil, nil
    step(45)
    assert(not m.swimming and not m.waterY)
    local _, ankle, front = f:near("foot_r")
    assert(ankle < 0.14 and abs(front) < 0.25)
end

-- Lake wind and surf remain local even during the same storm.
local lake, sea, calm, swell = sites[5].dive, sites[2].dive, 0, 0
local storm = {weather = {1,1,0,1}}
for t = 0, 30, 0.25 do
    storm.seconds = t
    calm = max(calm, abs(waves(lake.x, lake.z, storm)))
    swell = max(swell, abs(waves(sea.x, sea.z, storm)))
end
assert(calm < 0.24 and swell > 0.45)
