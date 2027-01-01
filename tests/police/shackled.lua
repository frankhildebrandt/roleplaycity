-- Cuffed hands stay together in every way of sitting, lying, walking and riding, in front as well as behind the back.
local Beds = require("games.linden.rest.beds")
local Levels = require("games.linden.levels")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Pose = require("games.linden.rest.pose")
local Postures = require("games.linden.postures")
local sole = require("games.linden.character.animation.soles")
local world = require("engine.world").new(require("games.linden").layout)
local bare = require("games.linden.gear.slots").held
local step = 1 / 60

local function person(body, state, bed)
    local look, rig = Look.neutral(), Rig.new("assets/characters/" .. (body == 1 and "male" or "female") .. ".glb")
    look.body = body
    local player = {id = 3, x = 0, z = 0, yaw = 0, speed = 0, state = {look = Look.encode(look), walk = 1, wave = 0, floor = 0}}
    for key, value in pairs(state) do player.state[key] = value end
    if bed then
        player.x, player.z = bed:point(-bed.pillow, 0)
        player.yaw, player.state.bed = bed.yaw, bed.id
    end
    return {player = player, motion = Motion.new(rig:pose(), body, 5, nil, sole(body), look), rest = bed and Pose.new(), time = 10}
end

local function pass(one, seconds)
    local layer = one.rest and Levels.view(world, 0)
    for _ = 1, seconds / step do
        one.time = one.time + step
        one.player.distance = (one.player.distance or 0) + one.player.speed * step
        one.motion:apply(one.rest and one.rest:actor(one.player) or one.player, one.time, nil, layer)
        if one.rest then
            one.motion.ground = layer:height(one.motion.x, one.motion.z)
            one.rest:apply(one.player, one.time, one.motion, layer)
            one.motion.arms.shackled:bind(one.motion.arms)
        end
    end
end

local function gap(one)
    local pose = one.motion.pose
    local ax, ay, az = pose:point("hand_l", pose:pivot("hand_l"))
    local bx, by, bz = pose:point("hand_r", pose:pivot("hand_r"))
    return math.sqrt((ax - bx)^2 + (ay - by)^2 + (az - bz)^2)
end

local bed, worst = Beds.list(world)[1], 0

local function check(name, body, state, speed, place)
    for cuffs = 1, 2 do
        state.cuffs = cuffs
        local one = person(body, state, place)
        one.player.speed = speed or 0
        pass(one, 1.5)
        local way = gap(one)
        worst = math.max(worst, way)
        assert(way < 0.12, ("%s: the hands of body %d in cuffs %d are %.3f m apart"):format(name, body, cuffs, way))
    end
end

for body = 1, 2 do
    check("standing", body, {})
    for walk = 1, 6 do check("walk " .. walk, body, {walk = walk}, 3.25) end
    for influence = 1, 5 do check("influence " .. influence, body, {influence = influence}, 1.5) end
    check("sitting", body, {sitting = true})
    check("held goods", body, {gear = {left = "suitcase", right = "coffee", back = "pack"}}, 1.5)
    check("passenger", body, {sitting = true, car = 1, seat = 2})
    for _, id in ipairs(Postures.seat) do check("seat " .. id, body, {sitting = true, pose = id}) end
    check("lying", body, {}, nil, bed)
    for _, id in ipairs(Postures.bed) do check("bed " .. id, body, {pose = id}, nil, bed) end
end

-- What stays locked in cuffed hands does not show between them.
local laden = {gear = {left = "suitcase", right = "coffee"}}
assert(bare(laden, "left") == "suitcase" and bare(laden, "right") == "coffee")
laden.cuffs = 2
assert(not bare(laden, "left") and not bare(laden, "right"))
print(("PASS shackled | hands at most %.0f mm apart"):format(worst * 1000))
