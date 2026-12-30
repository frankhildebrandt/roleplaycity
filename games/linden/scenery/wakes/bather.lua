local placed = require("games.linden.character.placed")
local min, max = math.min, math.max
local wading = {radius = 0.16, calm = 0.55, slope = 0.70, fast = 3.2, length = 0.42, foam = 0.65, life = 2.8, rest = 1.4}
local swimming = {radius = 0.26, calm = 0.20, slope = 0.20, fast = 1.9, length = 0.55, foam = 0.36, life = 4.5, rest = 1.1}
local surface = 0.45    -- metres of water above a swimmer that hide all movement

local function plunge(rings, splash, x, y, z, dx, dz, impact, time)
    rings:plunge(x, z, impact)
    if impact > 0.12 then splash:throw(x, y, z, dx, dz, impact, time) end
end

-- Swimmers draw a trail. Below the surface it ends, and passing the surface throws the water up.
local function swim(rings, splash, track, actor, motion, level, time)
    local below = actor.state.depth > surface
    if track.below ~= nil and track.below ~= below then
        plunge(rings, splash, motion.x, level, motion.z, 0, 0, 0.35, time)
    end
    track.below = below
    if not below then rings:push(track, motion.x, motion.z, time, swimming) end
end

-- A foot that comes down on the water splashes as hard as it falls.
local function step(rings, splash, track, slot, x, y, z, level, time, dt)
    local over, last = y - level, track[slot]
    track[slot] = over
    if not last or last <= 0 or over > 0 or dt <= 0 then return end
    local impact = min(1, max(0, (last - over) / dt - 0.3) / 5)
    plunge(rings, splash, x, level, z, 0.4 * track.dx, 0.4 * track.dz, impact, time)
end

-- How a figure disturbs the water with this height. Its feet tell whether it stands in it, on a pier or in the air.
return function(rings, splash, track, actor, motion, level, time)
    local dt = time - (track.time or time)
    track.dx = dt > 0 and (motion.x - track.x) / dt or 0
    track.dz = dt > 0 and (motion.z - track.z) / dt or 0
    track.time, track.x, track.z = time, motion.x, motion.z
    if actor.state.depth then return swim(rings, splash, track, actor, motion, level, time) end
    track.below = nil
    local world, wet = placed(motion, motion.ground), false
    for i, foot in ipairs(motion.gait.feet) do
        local x, y, z = world(foot:contacts(motion.pose, motion.gait.legs[i]))
        step(rings, splash, track, i, x, y, z, level, time, dt)
        wet = wet or y < level
    end
    if wet then rings:push(track, motion.x, motion.z, time, wading) else track.ring = nil end
end
