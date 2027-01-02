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

local function sun(body, u, y, r)
    local loop, count = {}, body:steps(28, 10)
    for i = 0, count do
        local a = 2*math.pi*i/count
        loop[i+1] = body.hull:at("wall", u + r*math.cos(a), y + r*math.sin(a), -0.002)
    end
    body:fill(loop, orange)
end

function Livery.build(body, panels)
    for _, p in ipairs(panels) do if p.dunes then dunes(body, p[1] + 0.045, p[2] - (p.dunes == "open" and 0 or 0.045)) end end
    sun(body, 3.45, 0.68, 0.17)
end

return Livery
