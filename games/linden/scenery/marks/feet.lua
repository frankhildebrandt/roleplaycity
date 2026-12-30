local Wind = require("games.linden.environment.wind")
local Underfoot = require("games.linden.island.underfoot")
local exposure = require("games.linden.island.exposure")
local Kinds = require("games.linden.scenery.marks.kinds")
local soft = {sand = {strength = 1, life = 110}, earth = {strength = 0.55, life = 70}, snow = {strength = 1, life = 240}}
local sin, tan, max = math.sin, math.tan, math.max

local function barefoot(look)
    return look and (look.shoeCut or 1) == 1 and look.shoes == 4
end

-- The print lies under the sole, between the heel and the tip of the toes.
local function print(foot, root, look)
    local at, sole, scale = foot.at, foot.sole, root.scale
    local toes, heel = foot.front + sole.tip, sole.heel
    local ahead = (toes - heel) / 2
    local px, pz = at.x - sin(at.yaw) * ahead, at.z - math.cos(at.yaw) * ahead
    local length = (toes + heel) * scale
    return {x = root.x + (px * root.cos + pz * root.sin) * scale, z = root.z + (pz * root.cos - px * root.sin) * scale,
            y = root.ground + (at.y + ahead * tan(at.tilt)) * scale, yaw = root.yaw + at.yaw, rise = tan(at.tilt),
            length = length, width = foot.sign * 0.37 * length, shape = barefoot(look) and Kinds.shape.foot or Kinds.shape.sole}
end

-- Water on the soles lasts for a dozen steps on hard ground and rubs off faster in grass and sand.
local function soak(track, actor, surface)
    local body = actor.wetness and actor.wetness.amount or 0
    if surface == "wet" then track.wet = 1 end
    if body > 0.5 then track.wet = max(track.wet, body) end
end

local function tread(track, renderer, actor, avatar, foot, outside, moisture, snow)
    local mark = print(foot, avatar.motion.gait.root, avatar.look)
    local surface = outside and Underfoot.surface(mark.x, mark.z, moisture) or "inside"
    local ground, above
    if outside and snow and Underfoot.snowy(mark.x, mark.z, mark.y) then
        ground, above, surface = "snow", 9, "wet"
    elseif outside then
        ground, above = Underfoot.soft(mark.x, mark.z, mark.y)
    end
    soak(track, actor, surface)
    local kind = soft[ground]
    if kind then
        mark.matter, mark.strength, mark.life = Kinds.matter.dent, kind.strength, kind.life
        mark.above, mark.exposure = above, above < 1.2 and exposure(mark.x, mark.z) or 0
        renderer:mark(mark)
    elseif track.wet > 0.12 and surface ~= "wet" and not ground then
        mark.matter, mark.strength, mark.life = Kinds.matter.wet, track.wet, outside and 45 or 70
        mark.open = outside and 1 or 0
        renderer:mark(mark)
    end
    track.wet = track.wet * (ground and 0.6 or 0.87)
end

-- A foot leaves its print when it touches the ground, on the spot where the gait keeps it. The first look at a figure
-- only notes how it stands.
return function(track, renderer, world, actor, avatar, moisture, snow, time)
    local motion, state = avatar.motion, actor.state
    local standing = not (state.depth or state.car or state.bed or state.sitting or state.climb or state.ragdoll)
        and motion.leap.height <= 0.03
    if state.depth then track.wet = 1 end
    for i, foot in ipairs(motion.gait.feet) do
        local down = standing and foot.planted
        if down and track[i] == false then
            tread(track, renderer, actor, avatar, foot, Wind.reaches(motion, world, actor, time), moisture, snow)
        end
        track[i] = down or false
    end
end
