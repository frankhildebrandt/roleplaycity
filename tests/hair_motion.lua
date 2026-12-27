local Hair = require("games.linden.character.hair_motion")
local Wind = require("games.linden.environment.wind")
local Look = require("games.linden.character.look")
local fake = {rotate = function() end}

local look = Look.neutral()
local function response(id, hz)
    look.hair = id
    local motion = {pose = fake, body = look.body, flex = Hair.flex(look), gait = {move = 0, run = 0},
                    face = {pitch = 0, yaw = 0}, breeze = 1, roll = 0, rollSpeed = 0, tip = 0,
                    tipSpeed = 0, lift = 0, liftSpeed = 0}
    for _ = 1, hz do Hair.step(motion, 0, 1/hz, 0) end
    local sway = math.abs(motion.tip)
    motion.breeze = 0
    for _ = 1, 2*hz do Hair.step(motion, 0, 1/hz, 0) end
    assert(math.abs(motion.roll) + math.abs(motion.tip) < 0.001)
    local p = {state = {}, speed = 5}
    Hair.forces(motion, p, nil, 1)
    p.speed = 0
    Hair.forces(motion, p, nil, 1 + 1/hz)
    assert((motion.liftSpeed > 0) == (motion.flex > 0))
    return sway
end

for id = 1, Look.limits.hair do
    assert(math.abs(response(id, 30) - response(id, 120)) < 0.002)
end
assert(response(12, 60) == 0 and response(66, 60) == 0)
assert(response(62, 60) > response(8, 60) and response(8, 60) > response(5, 60))
look.hat = 2
assert(response(62, 60) == 0)
local weather = {1,1,0,0}
local cell = {shops = {}, solids = {}}
local world = {grid = {at = function() return cell end}, height = function() return 0 end,
               environment = {seconds = 11, weather = weather}, open = {}}
local player, motion = {x = 0, z = 0, state = {}}, {height = 1.65}
assert(Wind.exposure(motion, world, player, 0) == Wind.speed(0,0,11,weather))
cell.solids[1] = {x = 0, z = 0, w = 3, d = 3, y = 2.4, h = 0.1}
assert(Wind.exposure(motion, world, player, 1) == 0)
print("Hair follows loose lengths and weather, settles indoors, and stays pinned under hats")
