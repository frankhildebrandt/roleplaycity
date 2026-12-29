local Game = require("games.linden")
local Rest = require("games.linden.rest")
local Beds = require("games.linden.rest.beds")
local Pose = require("games.linden.rest.pose")
local Motion = require("games.linden.character.motion")
local sole = require("games.linden.character.animation.soles")
local Levels = require("games.linden.levels")
local access = require("tests.rest_access")
local world = require("engine.world").new(Game.layout)

-- Measure the skinned skeleton relative to the cover, in the furniture's own axes.
local function point(bed, motion, bone, height, depth)
    local pose = motion.pose
    local x, y, z = pose:pivot(bone)
    x, y, z = pose:point(bone, x, height or y, z + (depth or 0))
    local yaw = motion.yaw - bed.item.yaw
    local c, s = math.cos(yaw) * motion.scale, math.sin(yaw) * motion.scale
    local u, v = bed:localPoint(motion)
    return u + c*x + s*z, motion.ground + motion.offset + motion.scale*y - bed.y, v + c*z - s*x
end

local function animate(player, motion, rest, time)
    local layer = Levels.view(world, player.state.floor)
    motion:apply(rest:actor(player), time, nil, layer)
    motion.ground = layer:height(motion.x, motion.z)
    rest:apply(player, time, motion, layer)
end

-- Joining late must give a settled pose, even for the tallest and shortest characters.
local function settled(rig, body, height, bed, side, cut)
    local player = Game.spawn(body, "Anne")
    local floor, edge = access(world, bed)
    player.state.floor = floor
    player.x, player.z = bed:point(edge(0.12 * side))
    assert(Rest.use(world, player, {player}) and player.state.bed == bed.id)
    local motion = Motion.new(rig:pose(), body, height, nil, sole(body, cut))
    animate(player, motion, Pose.new(), 0)
    local hx, hy, hz = point(bed, motion, "head")
    local _, py, pz = point(bed, motion, "pelvis")
    assert(motion.lying == 1 and math.cos(motion.yaw - bed.yaw) > 0.999)
    assert(math.abs(hx - side * bed.pillow) < 0.03 and math.abs(hz + bed.head) < 0.09)
    assert(hz < pz and py > 0.09 and py < 0.15 and hy > py + 0.04, "Bad mattress contact")
    if bed.item.shape.id == "krankenhaus_liege" then assert(hy > 0.29, "Missed raised headrest") end
    for i, suffix in ipairs({"l", "r"}) do
        local shoe = motion.gait.feet[i]
        local _, heel, foot = point(bed, motion, "foot_" .. suffix, cut and shoe.heelY or 0.04, cut and shoe.heelZ or 0.064)
        local _, hand = point(bed, motion, "middle_03_" .. suffix)
        assert(math.abs(heel - bed.runner) < 0.04 and foot > pz + 0.70 and foot < bed.halfLength)
        assert(hand > -0.01 and hand < 0.10)
    end
    local x, y, z = point(bed, motion, "eye_l")
    local a, b, c = point(bed, motion, "eye_r")
    local ex, ez = bed:point((x + a) / 2, (z + c) / 2)
    assert(y > hy + 0.05 and math.abs((y + b) / 2 + bed.y - motion.ground - motion.eyeY) < 0.001)
    assert(math.abs(motion.eyeX - ex) < 0.001 and math.abs(motion.eyeZ - ez) < 0.001)
    return motion.eyeY
end

-- Follow the head through a full round trip and an interrupted entry at 60 Hz.
local function transition(rig, body, bed, u, v, cut)
    local player = Game.spawn(body, "Anne")
    player.state.floor = access(world, bed)
    local motion, rest = Motion.new(rig:pose(), body, 5, nil, sole(body, cut)), Pose.new()
    player.x, player.z = bed:point(u, v)
    player.yaw = math.atan2(player.x - bed.x, player.z - bed.z)
    animate(player, motion, rest, 0)
    local x, y, z = point(bed, motion, "head")
    for frame = 1, 260 do
        if frame == 1 or frame == 110 or frame == 200 or frame == 230 then
            assert(Rest.use(world, player, {player}))
        end
        local previous = motion.lying
        animate(player, motion, rest, frame / 60)
        local a, b, c = point(bed, motion, "head")
        assert((a-x)^2 + (b-y)^2 + (c-z)^2 < 0.10^2, "Head jumped during transition")
        x, y, z = a, b, c
        assert((motion.lying - previous) * (player.state.bed and 1 or -1) >= 0)
        if frame == 105 then assert(motion.lying == 1) end
        if frame == 220 then assert(motion.lying > 0 and motion.lying < 1) end
    end
    assert(motion.lying == 0 and not motion.eyeX and not motion.eyeZ and y > 0.65)
    assert(motion.x == player.x and motion.z == player.z)
    assert(Rest.use(world, player, {player}))
    animate(player, motion, rest, 10)
    assert(motion.lying == 1 and Rest.use(world, player, {player}))
    player.x, player.z = 0, 0
    animate(player, motion, rest, 10.01)
    assert(motion.lying == 0 and motion.x == 0 and motion.z == 0)
end

-- Held sprint must not kick through the footboard or snap to the moving actor halfway up.
local function sprint(rig, body)
    local bed, player = Rest.get(world, 2), Game.spawn(body, "Anne")
    local motion, rest = Motion.new(rig:pose(), body, 5), Pose.new()
    player.x, player.z = bed:point(0, bed.halfLength + 0.42)
    assert(Rest.use(world, player, {player}))
    animate(player, motion, rest, 0)
    assert(Rest.use(world, player, {player}))
    local _, _, last = point(bed, motion, "head")
    for frame = 1, 30 do
        player.speed, player.distance, player.yaw = 5.8, 5.8 * frame / 60, bed.yaw
        player.x, player.z = bed:point(0, bed.halfLength + 0.42 + player.distance)
        animate(player, motion, rest, frame / 60)
        local _, _, head = point(bed, motion, "head")
        assert(math.abs(head - last) < 0.35 and player.speed == 5.8, "Interrupted sprint")
        last = head
        if frame <= 8 then
            assert(motion.gait.move == 0)
            for _, foot in ipairs({"foot_l", "foot_r"}) do
                local _, heel, depth = point(bed, motion, foot, 0.04, 0.064)
                if math.abs(depth - 1.07) < 0.09 then assert(heel > bed.board) end
            end
        end
    end
    assert(motion.lying == 0 and motion.gait.run == 1)
    assert((motion.x - player.x)^2 + (motion.z - player.z)^2 < 0.002^2, "The run left its place")
end

for body, name in ipairs({"male", "female"}) do
    local rig = Rig.new("assets/characters/" .. name .. ".glb")
    for _, bed in ipairs(Beds.list(world)) do
        for height = 1, 9 do
            local eye = settled(rig, body, height, bed, 1)
            if bed.board > 0 then
                for _, cut in ipairs({29, 46}) do
                    assert(math.abs(settled(rig, body, height, bed, 1, cut) - eye) < 0.0001)
                end
            end
            if bed.pillow > 0 then settled(rig, body, height, bed, -1) end
        end
    end
    transition(rig, body, Rest.get(world, 1), 0.75, 0)
    transition(rig, body, Rest.get(world, 2), 0, 1.56)
    transition(rig, body, Rest.get(world, 2), 0, 1.56, 46)
    transition(rig, body, Rest.get(world, 4), -0.12, 1.52)
    transition(rig, body, Rest.get(world, 5), -0.12, 1.52)
    transition(rig, body, Rest.get(world, 5), -0.12, 1.52, 46)
    sprint(rig, body)
end
