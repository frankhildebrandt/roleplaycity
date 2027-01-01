-- Whoever fell first lies on the stretcher as straight as anybody else, and stands upright afterwards.
local Game = require("games.linden")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Numbers = require("games.linden.aid.litter.numbers")
local Pose = require("games.linden.rest.pose")
local Ragdoll = require("games.linden.character.ragdoll")
local world = require("engine.world").new(Game.layout)
Game.prepare(world)
local car
for _, other in pairs(world.vehicles.list) do if other.kind == 17 and other.z < 0 then car = other end end
local litter = world.litters:add(1, car.id)
litter.stage, litter.x, litter.z, litter.yaw = "free", -108, 80, 0
world.litters:settle(litter, nil, 9)
local rig, sole = Rig.new("assets/characters/male.glb"), require("games.linden.character.animation.soles")
local bones = {"pelvis", "spine_03", "head", "hand_l", "hand_r", "calf_l", "calf_r", "foot_l", "foot_r"}

local function figure(fallen)
    local player, pose, time = Game.spawn(2, "Emil"), rig:pose(), 0
    local motion, rest = Motion.new(pose, 1, 1, nil, sole(1)), Pose.new()
    local ragdoll = Ragdoll.new(pose, Look.decode(player.state.look))
    player.x, player.z, player.yaw = -108, 78, 0
    local function run(seconds)
        for _ = 1, seconds * 30 do
            time = time + 1/30
            motion:apply(rest:actor(player), time, nil, world)
            motion.ground = 0
            rest:apply(player, time, motion, world)
            ragdoll:apply(player, time, motion, world)
        end
    end
    local function places()
        local list = {}
        for _, bone in ipairs(bones) do list[#list+1] = {pose:point(bone, pose:pivot(bone))} end
        return list
    end
    player.state.ragdoll = fallen
    run(2)
    player.state.bed, player.x, player.z, player.yaw = Numbers.beds + 1, litter.x, litter.z, litter.bed.yaw
    run(3)
    local lying = places()
    player.state.bed, player.state.ragdoll = nil, nil
    player.x, player.yaw = -107, 0
    run(3)
    return lying, places()
end

local function same(a, b, label)
    for i, bone in ipairs(bones) do
        local away = math.sqrt((a[i][1]-b[i][1])^2 + (a[i][2]-b[i][2])^2 + (a[i][3]-b[i][3])^2)
        assert(away < 0.02, ("%s: %s is %.2f m away"):format(label, bone, away))
    end
end
local lying, standing = figure()
local after, upright = figure(true)
same(lying, after, "On the stretcher")
same(standing, upright, "Back on the feet")
