local random, sin, cos, pi, ceil = math.random, math.sin, math.cos, math.pi, math.ceil
local gravity = 9.81
local Splash = {limit = 48}
Splash.__index = Splash

function Splash.new()
    return setmetatable({drops = {}}, Splash)
end

-- Throw a crown of drops. The shader repeats the path of every drop, see drops.glsl, so its phase starts right now and the
-- mesh goes when all have landed. A drop that starts a moment later than the next one also gets its own size.
function Splash:throw(x, y, z, dx, dz, power, time)
    if #self.drops >= Splash.limit then return end
    local top = 0.8 + 2.6 * power
    local g, life = Geometry.new(), 2 * top / gravity
    for i = 1, ceil(12 + 60 * power) do
        local a, out = 2 * pi * random(), (0.25 + 0.75 * random()) * (0.3 + 1.1 * power)
        g:drop(x + 0.1 * sin(a), y, z + 0.1 * cos(a), dx + out * sin(a), top * (0.35 + 0.65 * random()), dz + out * cos(a),
               (-time / life - i * 0.0007) % 1, life, 0.010 + 0.006 * power, 0.12, 0.8)
    end
    g:upload()
    table.insert(self.drops, {mesh = g, till = time + life})
end

function Splash:draw(renderer, time)
    for i = #self.drops, 1, -1 do
        local drop = self.drops[i]
        if time >= drop.till or time < drop.till - 10 then
            drop.mesh:release()
            table.remove(self.drops, i)
        else
            renderer:particles(drop.mesh)
        end
    end
end

return Splash
