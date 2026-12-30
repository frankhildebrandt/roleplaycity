local min, random = math.min, math.random
local Rings = {stride = 0.18}
Rings.__index = Rings

-- The list for renderer:ripple, seven numbers per ring: place, first radius, slope, length of the wave, foam and life.
function Rings.new()
    return setmetatable({}, Rings)
end

function Rings:add(x, z, radius, slope, length, foam, life)
    local n = #self
    self[n + 1], self[n + 2], self[n + 3], self[n + 4] = x, z, radius, slope
    self[n + 5], self[n + 6], self[n + 7] = length, foam, life
end

-- Something that falls in. The impact runs from zero to one.
function Rings:plunge(x, z, impact)
    self:add(x, z, 0.12 + 0.3 * impact, 0.2 + 0.4 * impact, 0.32 + 0.25 * impact, min(1, 1.3 * impact), 1.8 + 2 * impact)
end

-- Something that pushes on through the water sends a ring out every few hand widths. Those of a fast one pile up to a
-- wedge behind it. No two strokes are alike, or the wedge would look drawn with a ruler. Whoever stays in place stirs
-- the water now and then.
function Rings:push(track, x, z, time, look)
    local last = track.ring
    if not last then track.ring = {x = x, z = z, time = time} return end
    local way, wait = math.sqrt((x - last.x)^2 + (z - last.z)^2), time - last.time
    if way < Rings.stride and wait < look.rest then return end
    local pace = wait > 0 and min(1, way / wait / look.fast) or 0
    local slope = (look.calm + (look.slope - look.calm) * pace) * (0.4 + 1.2 * random())
    self:add(x, z, look.radius * (0.7 + 0.6 * random()), slope, look.length * (0.8 + 0.4 * random()), look.foam * pace * pace, look.life)
    track.ring = {x = x, z = z, time = time}
end

return Rings
