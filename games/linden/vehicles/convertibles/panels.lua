local profiles = require("games.linden.vehicles.convertibles.profiles")
local Panels = {}

-- Draw the right half and reverse the winding in its reflection across the centreline.
function Panels.triangle(g, a, b, c, color)
    g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    g:triangle(-a[1],a[2],a[3], -c[1],c[2],c[3], -b[1],b[2],b[3], color)
end

function Panels.quad(g, a, b, c, d, color)
    Panels.triangle(g, a, b, c, color)
    Panels.triangle(g, a, c, d, color)
end

-- A section runs up the right flank and inwards across the bonnet or roof.
function Panels.join(g, front, rear, color)
    for i = 2, math.min(#front, #rear) do
        Panels.quad(g, front[i-1], front[i], rear[i], rear[i-1], color)
    end
end

-- A shallow arch with an oval section. Both ends are buried in the pillars.
function Panels.header(g, w, y, z, h, depth, color)
    local last
    for _, t in ipairs({0, 0.72, 1}) do
        local row = {}
        for i = 0, 12 do
            local a = i*math.pi/6
            row[i+1] = {w*t, y-0.017*t*t+h*math.sin(a), z-depth*math.cos(a)}
        end
        if last then Panels.join(g, last, row, color) end
        last = row
    end
end

-- Counterclockwise outline in the X/Y plane, reflected onto both corners of the car.
function Panels.face(g, z, outline, color)
    local start = {outline[1],outline[2],z}
    local last = {outline[3],outline[4],z}
    for i = 5, #outline, 2 do
        local p = {outline[i],outline[i+1],z}
        if z < 0 then Panels.triangle(g, start, p, last, color)
        else Panels.triangle(g, start, last, p, color) end
        last = p
    end
end

function Panels.stripe(g, spec, z0, z1, y0, y1, width, color)
    local x = spec.stripeX + 0.004
    Panels.quad(g, {x,y0,z0}, {x,y0+width,z0}, {x,y1+width,z1}, {x,y1,z1}, color)
end

-- Follow the break below the shoulder, including where the wings flare over a wheel.
function Panels.band(g, model, first, last, offset, width, color)
    local rows = profiles(model, 0)
    local previous
    for i = rows.index[first], rows.index[last] do
        local z, w, y = unpack(rows[i])
        local line = {{w+0.004,y-offset-width,z}, {w+0.004,y-offset,z}}
        if previous then Panels.join(g, previous, line, color) end
        previous = line
    end
end

return Panels
