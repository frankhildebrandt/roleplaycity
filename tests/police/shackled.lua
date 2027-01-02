-- Cuffed hands stay together in every way of sitting, lying, walking and riding, in front as well as behind the back.
local Beds = require("games.linden.rest.beds")
local Levels = require("games.linden.levels")
local Look = require("games.linden.character.look")
local Motion = require("games.linden.character.motion")
local Pose = require("games.linden.rest.pose")
local Postures = require("games.linden.postures")
local Ragdoll = require("games.linden.character.ragdoll")
local Rotation = require("games.linden.character.animation.rotation")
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

-- How far the hands are in front of the spine, along the way the chest faces.
local function ahead(pose)
    local x, y, z = pose:pivot("spine_03")
    local ox, oy, oz = pose:point("spine_03", x, y, z)
    local fx, fy, fz = pose:point("spine_03", x, y, z - 1)
    local hx, hy, hz = pose:point("hand_r", pose:pivot("hand_r"))
    return (hx - ox) * (fx - ox) + (hy - oy) * (fy - oy) + (hz - oz) * (fz - oz)
end

-- Somebody who faints keeps the hands together on their side of the body until they stand again, and comes to rest. The
-- cuffs also close around somebody who already lies still, at the second "closed". The id decides the way of falling.
local function faint(body, id, cuffs, closed)
    local one = person(body, {cuffs = closed == 0 and cuffs or nil})
    one.player.id = id
    pass(one, 1)
    local state, motion, far = one.player.state, one.motion, 0
    local ragdoll = Ragdoll.new(motion.pose, Look.decode(state.look))
    for i = 0, 12 / step do
        local now = i * step
        if now >= closed then state.cuffs = cuffs end
        state.ragdoll = now < 10.5 or nil
        pass(one, step)
        motion.arms.shackled:bind(motion.arms)
        motion.ground = 0
        ragdoll:apply(one.player, one.time, motion, nil)
        if closed == 0 or now > closed + 1.2 then
            far = math.max(far, gap(one))
            assert((ahead(motion.pose) > 0) == (cuffs == 1), "The hands changed the side of the body")
        end
        if i == 10 / step then
            assert(ragdoll.rig.sleeping, "Somebody in cuffs never comes to rest")
            assert(ragdoll.rig[3].y < 0.31, "Somebody in cuffs sits instead of lying")
        end
    end
    worst = math.max(worst, far)
    assert(far < 0.13, ("fallen: the hands of body %d in cuffs %d, closed at %d s, are %.3f m apart"):format(body, cuffs, closed, far))
end

for body = 1, 2 do
    for _, id in ipairs({1, 2, 3, 6}) do
        for cuffs = 1, 2 do
            faint(body, id, cuffs, 0)
            faint(body, id, cuffs, 3)
        end
    end
end

-- A tie sits in the middle between both wrists and runs from one to the other. Only the chain of real cuffs hangs free.
local function tied(body, tie)
    local one = person(body, {cuffs = 2, tie = tie})
    pass(one, 1.5)
    local pose, drawn = one.motion.pose, {}
    local renderer = {attach = function(_, _, _, joint, x, y, z, yaw, pitch, roll)
        drawn[#drawn + 1] = {joint, {x, y, z}, Rotation.euler(Rotation.new(), pitch, yaw, roll)}
    end, draw = function() error("A tie has no chain") end}
    one.motion.arms.shackled:draw(renderer, one.motion, Look.decode(one.player.state.look), 2, one.time)
    assert(#drawn == 1, "One tie for both hands")
    local joint, at, turn = unpack(drawn[1])
    local function place(reach)
        local x, y, z = Rotation.apply(turn, reach, 0, 0)
        return {pose:point(joint, at[1] + x, at[2] + y, at[3] + z)}
    end
    local half = gap(one) / 2
    for side, reach in pairs({hand_r = -half, hand_l = half}) do
        local p, x, y, z = place(reach), pose:point(side, pose:pivot(side))
        local way = math.sqrt((p[1] - x)^2 + (p[2] - y)^2 + (p[3] - z)^2)
        assert(way < 0.045, ("tie %d of body %d is %.3f m beside %s"):format(tie, body, way, side))
    end
end

-- Meshes need a window. Here only their place counts.
local real = Geometry
Geometry = {new = function() return setmetatable({}, {__index = function() return function() end end}) end}
for body = 1, 2 do for tie = 1, 2 do tied(body, tie) end end
Geometry = real

-- What stays locked in cuffed hands does not show between them.
local laden = {gear = {left = "suitcase", right = "coffee"}}
assert(bare(laden, "left") == "suitcase" and bare(laden, "right") == "coffee")
laden.cuffs = 2
assert(not bare(laden, "left") and not bare(laden, "right"))
print(("PASS shackled | hands at most %.0f mm apart"):format(worst * 1000))
