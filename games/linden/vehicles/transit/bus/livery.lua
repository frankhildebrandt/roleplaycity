local orange = 0x3df5a639
-- The dunes of the island line: a bright wave with an orange crest above the skirt, and the sun behind the rear wheel.
local Livery = {}

local function dunes(body, from, to)
    local low, hull, rows, crest = body.shape.hem + 0.012, body.hull, {}, {}
    local count = body:steps(18, 6)
    for i = 0, count do
        local t = i/count
        local u = from + (to-from)*t
        local y = low + 0.03 + 0.075*(1 - math.cos(2*math.pi*(t + 0.12*math.sin(t*math.pi))))*(0.5 + 0.5*math.sin(math.pi*t))
        rows[i+1] = {hull:at("wall", u, low, -0.0035), hull:at("wall", u, y, -0.0035)}
        crest[i+1] = {rows[i+1][2], hull:at("wall", u, y + 0.022, -0.0035)}
    end
    body:grid(rows, body.accent)
    body:grid(crest, orange)
end

local function sun(body, count, depth)
    local loop = {}
    for i = 0, count do
        local a = 2*math.pi*i/count
        loop[i+1] = body.hull:at("wall", 3.45 + 0.17*math.cos(a), 0.68 + 0.17*math.sin(a), depth)
    end
    body:fill(loop, orange)
end

-- From afar a bright line, the dark skirt and plain dunes keep the colours of the near body.
function Livery.far(body, panels, lines)
    local s = body.shape
    local function field(a, b, c, d, low, high, color)
        local function at(u, y) return body.hull:at("wall", u, y, -0.014) end
        body:quad(at(a, low), at(b, high), at(c, high), at(d, low), color)
    end
    for _, p in ipairs(panels) do
        field(p[1], p[1], p[2], p[2], s.low, s.hem, body.plastic)
        local slope = 0.3 * (p[2]-p[1])
        if p.dunes then field(p[1], p[1] + slope, p[2] - slope, p[2], s.hem, 0.59, body.accent) end
    end
    for _, l in ipairs(lines) do field(l[1], l[1], l[2], l[2], s.line[1], s.line[2], body.accent) end
    sun(body, 6, -0.018)
end

function Livery.build(body, panels)
    for _, p in ipairs(panels) do if p.dunes then dunes(body, p[1] + 0.045, p[2] - (p.dunes == "open" and 0 or 0.045)) end end
    sun(body, body:steps(28, 10), -0.002)
end

return Livery
