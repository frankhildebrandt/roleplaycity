local Kinds = require("games.linden.scenery.wake.kinds")
local puff = require("games.linden.scenery.wake.puff")
local random, sin, cos = math.random, math.sin, math.cos
local cycle, share, gap = 3.6, 0.22, 0.11    -- seconds from breath to breath, the part of it that leaves the mouth, seconds between puffs

local function outside(actor, motion)
    local state = actor.state
    return motion and motion.openAir and not (state.car or state.bed or state.depth)
end

-- Breath shows in the cold, and smoke after every drag. People in a hurry breathe faster, and everybody in a rhythm of
-- their own.
return function(tracks, renderer, id, actor, avatar, cold, dt)
    local motion = avatar and avatar.motion
    local smoking = motion and not actor.state.car and motion.arms and motion.arms.meal:exhales()
    if not smoking and (cold <= 0 or not outside(actor, motion)) then return end
    local track = tracks[id] or {turn = random(), wait = 0}
    track.turn = (track.turn + dt * (1 + 0.35 * (actor.speed or 0)) / cycle) % 1
    track.wait = track.wait - dt
    if (smoking or track.turn < share) and track.wait <= 0 then
        track.wait = gap
        local dx, dz, reach = -sin(motion.yaw), -cos(motion.yaw), 0.17 * motion.scale
        puff(renderer, smoking and Kinds.tobacco or Kinds.breath, {
            x = motion.x + dx * reach, y = motion.ground + motion.eyeY - 0.08 * motion.scale, z = motion.z + dz * reach,
            dx = dx * (0.7 + 0.3 * random()), dy = -0.10, dz = dz * (0.7 + 0.3 * random()),
        }, smoking and 1 or cold, 1, 0)
    end
    return track
end
