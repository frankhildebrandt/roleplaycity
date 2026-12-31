local Wind = require("games.linden.environment.wind")
local Kinds = require("games.linden.scenery.marks.kinds")
local sin, tan = math.sin, math.tan

local function barefoot(look)
    return look and (look.shoeCut or 1) == 1 and look.shoes == 4
end

-- The print lies under the sole, between the heel and the tip of the toes.
local function imprint(foot, root, look)
    local at, sole, scale = foot.at, foot.sole, root.scale
    local toes, heel = foot.front + sole.tip, sole.heel
    local ahead = (toes - heel) / 2
    local px, pz = at.x - sin(at.yaw) * ahead, at.z - math.cos(at.yaw) * ahead
    local length = (toes + heel) * scale
    return {x = root.x + (px * root.cos + pz * root.sin) * scale, z = root.z + (pz * root.cos - px * root.sin) * scale,
            y = root.ground + (at.y + ahead * tan(at.tilt)) * scale, yaw = root.yaw + at.yaw, rise = tan(at.tilt),
            length = length, width = foot.sign * 0.37 * length, shape = barefoot(look) and Kinds.shape.foot or Kinds.shape.sole}
end

-- Soles dry even while standing still. A roof keeps rain off the floor but does not dry arriving shoes.
local function tread(patch, renderer, avatar, foot, outside, moisture, snow, time)
    local mark = imprint(foot, avatar.motion.gait.root, avatar.look)
    if patch.matter == Kinds.matter.wet then
        patch.amount = patch.amount * math.exp(-(time - patch.time) / 10)
    end
    patch.time = time
    if not outside or not Kinds.pickup(mark, patch, moisture, snow) then
        Kinds.transfer(mark, patch, outside, mark.shape == Kinds.shape.foot and 1 or 1.2)
    end
    if mark.matter then renderer:mark(mark) end
end

-- Only a landing leaves a print. Seeing a new pose after a jump in position establishes a fresh pair of contacts.
return function(track, renderer, world, actor, avatar, moisture, snow, time)
    local motion, state = avatar.motion, actor.state
    local standing = not (state.depth or state.car or state.bed or state.sitting or state.climb or state.ragdoll)
        and motion.leap.height <= 0.03
    local body = actor.wetness and actor.wetness.amount or 0
    if track.x and ((actor.x - track.x)^2 + (actor.z - track.z)^2 > 3^2 or time < track.time) then
        track[1], track[2], track.wet = nil, nil, body
    end
    track.x, track.z, track.time = actor.x, actor.z, time
    for i, foot in ipairs(motion.gait.feet) do
        local patch = track[i] or {}
        if state.depth or body > 0.5 and track.wet <= 0.5 then
            patch.matter, patch.amount, patch.time = Kinds.matter.wet, state.depth and 1 or body, time
        end
        local down = standing and foot.planted
        if down and patch.down == false then
            local outside = Wind.reaches(motion, world, actor, time)
            tread(patch, renderer, avatar, foot, outside, moisture, snow, time)
        end
        patch.down, track[i] = down or false, patch
    end
    track.wet = body
end
