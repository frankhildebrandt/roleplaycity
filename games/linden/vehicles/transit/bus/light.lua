local Cast = require("games.linden.vehicles.coachwork.cast")
local Glass = require("games.linden.vehicles.glass")
local glowing, plain, tinted = 0x01, 0x00, 0x15
-- What the lamps in the ceiling do to the saloon after dusk. Their light is worked into the colours once, so it needs
-- no lamp of the renderer. The place of the driver stays dim. "gain" is the strength of glowing colours in
-- shaders/world.glsl.
local Light = {}

local warm, power, gain = {1, 0.86, 0.67}, 1.4, 1.9
local lamp, height = 0.64, 2.56
local axle, hub, well = 2.18, 0.415, 0.484

local function linear(value) return (value / 255)^2.2 end

local function packed(r, g, b)
    local color = glowing
    for _, value in ipairs({r, g, b}) do
        color = color*256 + math.floor(255 * math.min(1, math.max(0, value))^(1/2.2) + 0.5)
    end
    return color
end

-- The wall behind the driver keeps most of the light away from the windscreen.
local function share(z) return 0.14 + 0.86 * math.min(1, math.max(0, (z + 2.95) / 0.4)) end

-- Both rows of lamps count as endless, and floor, walls and ceiling throw some of their light back.
local function bright(p, n)
    local sum = 0.36 - 0.1*n[2]
    for side = -1, 1, 2 do
        local x, y = side*lamp - p[1], height - p[2]
        local far = math.max(0.5, math.sqrt(x*x + y*y))
        sum = sum + math.max(0, x*n[1] + y*n[2]) / (far*far)
    end
    return power * share(p[3]) * sum
end

local function scaled(color, red, green, blue)
    return packed(red*linear(math.floor(color/65536) % 256), green*linear(math.floor(color/256) % 256), blue*linear(color % 256))
end

local function painted(color, p, n)
    local level = bright(p, n) / gain
    return scaled(color, level*warm[1], level*warm[2], level*warm[3])
end

-- From afar the tinted panes show the lit room as a whole, brighter towards the ceiling.
local function window(p)
    local level = share(p[3]) * (0.01 + 0.038*(p[2] - 1))
    return packed(level*warm[1], level*warm[2], level*warm[3])
end

local function dimmed(color, p)
    local level = share(p[3])
    return scaled(color, level, level, level)
end

local function inside(x, y, z)
    return math.abs(x) < 1.165 and y > 0.3 and y < 2.66 and z > -4.22 and z < 4.21
end

-- Sheets close to the hull that look away from the saloon belong to the outside, and so do the wheel wells.
local function outward(p, n)
    local across, rise = math.abs(p[3]) - axle, math.max(0, p[2] - hub)
    if math.abs(p[1]) > 0.505 and across*across + rise*rise < well*well then return true end
    return math.abs(p[1]) > 1.1 and p[1]*n[1] > 0.3 or math.abs(p[3]) > 3.9 and p[3]*n[3] > 1
end

local function normal(a, b, c)
    local u, v, w = b[1]-a[1], b[2]-a[2], b[3]-a[3]
    local d, e, f = c[1]-a[1], c[2]-a[2], c[3]-a[3]
    local x, y, z = v*f - w*e, w*d - u*f, u*e - v*d
    local length = math.max(1e-9, math.sqrt(x*x + y*y + z*z))
    return {x/length, y/length, z/length}
end

local function face(a, b, c, color)
    if type(color) ~= "number" or color < 0 then return color end
    local tag = math.floor(color / 0x1000000)
    if tag == tinted then return {window(a), window(b), window(c)} end
    local x, y, z = (a[1]+b[1]+c[1])/3, (a[2]+b[2]+c[2])/3, (a[3]+b[3]+c[3])/3
    if not inside(x, y, z) then return color end
    if tag == glowing then return {dimmed(color, a), dimmed(color, b), dimmed(color, c)} end
    if tag ~= plain then return color end
    local n = normal(a, b, c)
    if outward({x, y, z}, n) then return color end
    return {painted(color, a, n), painted(color, b, n), painted(color, c, n)}
end

-- A box takes the light of its broadest sides, a tube that of its middle.
local function facing(part)
    if part.name ~= "box" then return {(part[1]+part[4])/2, (part[2]+part[5])/2, (part[3]+part[6])/2}, {0, 0.3, 0} end
    local p, w, h, d = {part[1], part[2], part[3]}, part[4], part[5], part[6]
    if h <= w and h <= d then return p, {0, 1, 0} end
    return p, w < d and {p[1] > 0 and -1 or 1, 0, 0} or {0, 0.3, 0}
end

local function copy(part)
    local result, p, n = {}, facing(part)
    for key, value in pairs(part) do result[key] = value end
    local color = part[part.place]
    if color >= 0 and color < 0x1000000 and inside(p[1], p[2], p[3]) then result[part.place] = painted(color, p, n) end
    return result
end

-- A copy of a finished shape with the lamps of the saloon switched on.
function Light.on(cast)
    local lit, list = Cast.new(), cast.faces
    for i = 1, #list, 10 do
        local a, b, c = {list[i],list[i+1],list[i+2]}, {list[i+3],list[i+4],list[i+5]}, {list[i+6],list[i+7],list[i+8]}
        lit:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], face(a, b, c, list[i+9]))
    end
    for i, part in ipairs(cast.parts) do lit.parts[i] = copy(part) end
    local front = Glass.front(cast)
    if front then Glass.screen(lit, front[1], front[2]) end
    return lit
end

return Light
