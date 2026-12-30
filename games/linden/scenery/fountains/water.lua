-- Water that falls the way the pump sends it. All of it is one still mesh of drops, see shaders/drops.glsl.
local Water = {}
Water.__index = Water
local gravity = 9.81
local sin, cos, sqrt, pi = math.sin, math.cos, math.sqrt, math.pi

-- Rain comes with the mesh that it shares, runs only in wet weather and starts differently at every place.
function Water.new(x, z, rain)
    return setmetatable({g = rain or Geometry.new(), rain = rain ~= nil, x = x, z = z,
                         count = rain and math.floor(37 * x + 91 * z) % 9973 or 0}, Water)
end

-- A repeatable value between zero and one.
function Water:chance()
    self.count = self.count + 1
    return (sin(self.count * 12.9898) * 43758.5453) % 1
end

function Water:drop(x, y, z, dx, dy, dz, life, width, spread, cover)
    self.g:drop(self.x + x, y, self.z + z, dx, dy, dz, self:chance(), life, width, spread, cover, self.rain)
end

-- Where the water lands: a ragged crown, a patch of churned foam and rings that run away from it.
function Water:splash(x, level, z, strength, radius)
    for _ = 1, math.ceil(36 * strength) do
        local a, up = 2 * pi * self:chance(), sqrt(strength) * (0.8 + 1.5 * self:chance())
        self:drop(x, level, z, 0.55 * sin(a), up, 0.55 * cos(a), 2 * up / gravity, 0.008, 0.45, 0.9)
    end
    for _ = 1, math.ceil(14 * strength) do
        local a, r = 2 * pi * self:chance(), 0.10 * self:chance()
        self:drop(x + r * sin(a), level, z + r * cos(a), 0.15 * sin(a), 0.75, 0.15 * cos(a), 0.153, 0.024, 0.3, 0.6)
    end
    for i = 0, 3 do self.g:ripple(self.x + x, level + 0.004, self.z + z, (i + self:chance() * 0.4) / 4, 1.7, radius, 0.9, self.rain) end
end

-- A closed jet that frays with the time of flight. It lands at the given level.
function Water:jet(x, y, z, dx, dy, dz, level, look)
    local life = (dy + sqrt(dy * dy + 2 * gravity * (y - level))) / gravity
    for i = 1, look.count do
        local loose = i % 4 == 0
        self:drop(x, y, z, dx, dy, dz, life, look.width * (loose and 0.6 or 1), look.spread * (loose and 3 or 1), look.cover)
    end
    return x + dx * life, z + dz * life
end

function Water:finish()
    self.g:upload()
    return self.g
end

return Water
