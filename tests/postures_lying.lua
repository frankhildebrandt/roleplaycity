local Beds = require("games.linden.rest.beds")
local Levels = require("games.linden.levels")
local Look = require("games.linden.character.look")
local Measure = require("tests.postures_measure")
local Motion = require("games.linden.character.motion")
local Pose = require("games.linden.rest.pose")
local Postures = require("games.linden.postures")
local sole = require("games.linden.character.animation.soles")
local world = require("engine.world").new(require("games.linden").layout)
local places, furthest = Measure.places, Measure.furthest
local step = 1 / 60

-- The first bed of a model on the ground floor.
local function find(model)
    for _, bed in ipairs(Beds.list(world)) do
        if bed.item.shape.id == model and Levels.view(world, 0):height(bed.x, bed.z) > bed.item.y - 0.3 then return bed end
    end
    error("No bed " .. model)
end

local function person(body, bed)
    local look, rig = Look.neutral(), Rig.new("assets/characters/" .. (body == 1 and "male" or "female") .. ".glb")
    look.body = body
    local x, z = bed:point(-bed.pillow, 0)
    local player = {id = 3, x = x, z = z, yaw = bed.yaw, speed = 0,
                    state = {look = Look.encode(look), walk = 1, wave = 0, floor = 0, bed = bed.id}}
    return {player = player, motion = Motion.new(rig:pose(), body, 5, nil, sole(body), look), rest = Pose.new(), time = 10, base = bed.y}
end

local function pass(one, seconds, watch)
    local layer = Levels.view(world, 0)
    for _ = 1, math.ceil(seconds / step) do
        one.time = one.time + step
        one.motion:apply(one.rest:actor(one.player), one.time, nil, layer)
        one.motion.ground = layer:height(one.motion.x, one.motion.z)
        one.rest:apply(one.player, one.time, one.motion, layer)
        if watch then watch(one) end
    end
end

-- Roll from every pose into every other one, and cut each change short once.
local function changes(body, bed)
    local one = person(body, bed)
    pass(one, 1)
    for _, from in ipairs(Postures.bed) do
        for _, to in ipairs(Postures.bed) do
            one.player.state.pose = from
            pass(one, 0.7, Measure.smooth(("%d broken off for %d"):format(to, from), 0.06))
            one.player.state.pose = to
            pass(one, 1.9, Measure.smooth(("%d to %d"):format(from, to), 0.06))
        end
    end
    one.player.state.pose = nil
    pass(one, 2, Measure.smooth("plain", 0.06))
    local plain = person(body, bed)
    plain.time = one.time - step
    pass(plain, step)
    local way, joint = furthest(places(one), places(plain))
    assert(way < 0.03, ("The plain pose moved by %.3f m at %s"):format(way, joint or ""))
end

-- Everything lies on the mattress, and whoever joins late sees the same.
local function rested(body, bed)
    for _, id in ipairs(Postures.bed) do
        local one, guest = person(body, bed), person(body, bed)
        pass(one, 1)
        one.player.state.pose, guest.player.state.pose = id, id
        pass(one, 3)
        guest.time = one.time - step
        pass(guest, step)
        local now = places(one)
        local way, joint = furthest(now, places(guest))
        assert(way < 0.05, ("Pose %d starts %.3f m away at %s"):format(id, way, joint or ""))
        for _, name in ipairs({"foot_l", "foot_r"}) do assert(now[name][2] > 0.04 and now[name][2] < 0.19, "Feet of " .. id) end
        assert(now.pelvis[2] > 0.03 and now.pelvis[2] < 0.24 and now.head[2] > -0.02, "Body of " .. id)
    end
end

-- Get up from every pose without a jump and stand beside the bed.
local function rising(body, bed)
    for _, id in ipairs(Postures.bed) do
        local one = person(body, bed)
        one.player.state.pose = id
        pass(one, 2)
        one.player.state.bed, one.player.state.pose = nil, nil
        one.player.x, one.player.z = bed:point(bed.halfWidth + 0.4, 0)
        pass(one, 2)
        assert(one.motion.lying == 0 and one.motion.offset < 0.05, "Stuck in pose " .. id)
    end
end

for body = 1, 2 do
    changes(body, find("motel_einzelbett"))
    rested(body, find("motel_doppelbett"))
    rested(body, find("eigenheim_polsterbett"))
    rising(body, find("krankenhaus_bett"))
end
