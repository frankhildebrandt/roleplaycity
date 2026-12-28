local Figure = require("tests.animation_figure")
local Look = require("games.linden.character.look")
local moment = require("tests.idle_moment")
local flat = {height = function() return 0 end}

-- Sample the wrist and the base of the middle finger relative to an ellipse inside the dress.
local function clear(f, width, front, back)
    local ax, ay, az = f:near("pelvis")
    local scale = f.motion.scale
    local nearest = math.huge
    for _, joint in ipairs({"middle_01_l", "middle_01_r", "hand_l", "hand_r"}) do
        local x, y, z = f:near(joint)
        x, y, z = (x - ax)/scale, (y - ay)/scale, (z - az)/scale
        if y >= -0.22 and y <= 0.26 then
            local depth = z >= 0 and front or back
            nearest = math.min(nearest, (x/width)^2 + (z/depth)^2)
        end
    end
    return nearest
end

local function check(look, walk, act, hand)
    local f = Figure.new(look.body, {walk = walk}, flat, 5, nil, look)
    local idle = type(act) == "string"
    if idle then
        local id, time = moment(walk, act, hand)
        f.player.id, f.time = id, time - 7
    else
        f.player.speed = act
    end
    f:run(3, 30)
    local strength = (look.fullness - 5) / 4
    local width = 0.175 + 0.112 * strength
    local front = 0.165 + 0.172 * strength
    local back = 0.153 + 0.096 * strength
    local min = math.huge
    for i = 1, idle and 180 or 90 do
        if i == 136 then f.player.speed = 1.56 end
        f:step(idle and 1/30 or 1/60)
        min = math.min(min, clear(f, width, front, back))
    end
    assert(min >= 1 and min < math.huge, ("Hand inside dress or missed waist during %s (%d, %d)"):format(
        tostring(act), look.body, look.fullness))
end

for body = 1, 2 do
    for _, size in ipairs({5, 7, 9}) do
        local look = Look.neutral()
        look.build, look.fitness, look.dress, look.body = 9, 1, 13, body
        look.fullness, look.belly, look.hipWidth, look.armSize = size, size, size, size
        look.thighSize, look.glutes = size, size
        for _, side in ipairs({"l", "r"}) do
            check(look, 4, "forearm", side)
            check(look, 1, "clasp", side)
            check(look, 1, "hip", side)
        end
        for _, speed in ipairs({1.56, 3.25, 5.8, 7.6}) do check(look, 1, speed) end
    end
end
