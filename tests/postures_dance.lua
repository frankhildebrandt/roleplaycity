local Motion = require("games.linden.character.motion")
local sole = require("games.linden.character.animation.soles")
local Look = require("games.linden.character.look")
local Beds = require("games.linden.rest.beds")
local Dance = require("games.linden.gestures.dance")
local Emotes = require("games.linden.character.animation.emotes")
local Figure = require("tests.animation_figure")
local Levels = require("games.linden.levels")
local Pose = require("games.linden.rest.pose")
local Postures = require("games.linden.postures")
local Style = require("games.linden.client")
local world = require("engine.world").new(require("games.linden").layout)
local layer, step = Levels.view(world, 0), 1 / 60
local joints = {"pelvis", "head", "hand_l", "hand_r", "foot_l", "foot_r", "calf_l", "calf_r"}

local dances = {}
for id = Dance.first, Dance.last do
    if Emotes[id] and not Emotes[id].pole then dances[#dances + 1] = id end
end

local function find(model)
    for _, bed in ipairs(Beds.list(world)) do
        if bed.item.shape.id == model and layer:height(bed.x, bed.z) > bed.item.y - 0.3 then return bed end
    end
end

-- Somebody on a sofa without a world around it, or next to a bed.
local function person(body, bed)
    local look = Look.neutral()
    look.body = body
    local one = Figure.new(body, {look = Look.encode(look), walk = 1, floor = 0}, nil, 5, sole(body), look)
    one.player.yaw = bed and bed.yaw or 0
    one.rest, one.bed, one.camera = Pose.new(), bed, {first = true, yaw = 0, pitch = 0, look = function() end}
    return one
end

-- Rest in a pose, or get up with a dance. Whoever leaves a bed stands next to it.
local function rest(one, id)
    local state, bed = one.player.state, one.bed
    state.pose, state.wave, state.sitting, state.bed = id > 0 and id or nil, 0, not bed, bed and bed.id
    if bed then one.player.x, one.player.z = bed:point(-bed.pillow, 0) end
end

local function dance(one, emote)
    local state, bed = one.player.state, one.bed
    state.pose, state.sitting, state.bed, state.emote, state.wave = nil, false, nil, emote, 2
    if bed then one.player.x, one.player.z = bed:point(bed.halfWidth + 0.4, 0) end
end

local function apply(one)
    local motion, player = one.motion, one.player
    motion:apply(one.rest:actor(player), one.time, nil, one.bed and layer)
    motion.ground = one.bed and layer:height(motion.x, motion.z) or 0
    one.rest:apply(player, one.time, motion, layer)
end

-- Where the joints and the camera of the first person are in the world.
local function places(one)
    local motion, now = one.motion, {}
    one.ground = motion.ground
    for _, joint in ipairs(joints) do now[joint] = {one:at(joint)} end
    local view = Style.viewpoint(one.camera, one.player, one)
    now.camera = {view.x, view.ground + one.camera.height, view.z}
    return now
end

-- Nothing changes its speed by more than a quick step does.
local function pass(one, seconds, label)
    for _ = 1, math.ceil(seconds / step) do
        one.time = one.time + step
        local state = one.player.state
        if state.wave > 0 then state.wave = 2 - (2 - state.wave + 2 * step / Emotes[state.emote].period) % 2 end
        apply(one)
        local now, past, before = places(one), one.past, one.before
        for name, place in pairs(before and now or {}) do
            local way = 0
            for i = 1, 3 do way = way + (place[i] - 2 * past[name][i] + before[name][i])^2 end
            assert(way < 0.08^2, ("%s: %s jerks %.3f m"):format(label, name, math.sqrt(way)))
        end
        one.past, one.before = now, past
    end
end

-- Get up from every pose into a dance, and sit or lie down again out of it.
local function changes(body, bed)
    local one, poses = person(body, bed), {0, unpack(bed and Postures.bed or Postures.seat)}
    for i, id in ipairs(poses) do
        local emote = dances[(7 * i + body) % #dances + 1]
        local label = ("body %d, %s %d, dance %d"):format(body, bed and "lying" or "sitting", id, emote)
        rest(one, id)
        pass(one, 3.5, "To " .. label)
        dance(one, emote)
        pass(one, 3, "From " .. label)
        assert(Dance.current(one.player.state) == emote and one.motion.seated == 0 and one.motion.lying ~= 1)
    end
end

for body = 1, 2 do
    changes(body)
    changes(body, find("motel_einzelbett"))
end
