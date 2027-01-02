-- What hangs below the box of the truck: the tank, the battery, guards at the sides and the back, and the mudguards.
local Outline = require("games.linden.vehicles.coachwork.outline")
local Sheet = require("games.linden.vehicles.coachwork.sheet")
local sin, cos, pi = math.sin, math.cos, math.pi
local black, iron, metal, steel, amber = 0x1a2023, 0x243138, 0xbac6c6, 0x8f9a9d, 0xe58420

-- A container with round edges that lies along the car, from one Z to another.
local function container(sheet, corners, radius, from, to, color, near)
    local rows, front, back = {}, {}, {}
    for i, p in ipairs(Outline.round(corners, 0, radius, near and 4 or 1, {1,1,1,1})) do
        rows[i] = {{p[1], p[2], from}, {p[1], p[2], to}}
        front[i], back[i] = unpack(rows[i])
    end
    sheet:grid(rows, color, true, true)
    sheet:fill(front, color, false, true)
    sheet:fill(back, color, true, true)
end

local function box(x1, y1, x2, y2) return {{x1,y1}, {x2,y1}, {x2,y2}, {x1,y2}} end

-- The tank hangs on the left behind the cab, the battery and the air bottles on the right.
local function supplies(g, sheet, near)
    container(sheet, box(-1.03, 0.4, -0.62, 0.84), 0.1, -1.1, -0.1, metal, near)
    container(sheet, box(0.62, 0.43, 1.02, 0.84), 0.03, -1.1, -0.45, black, near)
    if not near then return end
    for _, z in ipairs({-0.88, -0.32}) do container(sheet, box(-1.036, 0.394, -0.614, 0.846), 0.104, z, z+0.05, iron, true) end
    g:tube(-0.95,0.82,-0.6, -0.99,0.87,-0.6, 0.045,0.045,12,black)
    g:box(0.82, 0.62, -0.775, 0.412, 0.012, 0.6, steel)
    for _, y in ipairs({0.52, 0.74}) do g:tube(0.88,y,-0.38, 0.88,y,0.1, 0.085,0.085,12,iron) end
end

-- Two rails keep people out from under the box. Posts carry them.
local function rails(g, near)
    for side = -1, 1, 2 do
        local from = side < 0 and -0.02 or 0.16
        for _, y in ipairs({0.5, 0.77}) do g:box(side*1.065, y, (from+1.42)/2, 0.03, 0.11, 1.42-from, metal) end
        if near then
            for _, z in ipairs({from+0.14, 1.28}) do
                g:box(side*1.035, 0.7, z, 0.035, 0.58, 0.06, iron)
                g:box(side*0.72, 0.95, z, 0.66, 0.05, 0.06, iron)
            end
            g:box(side*1.083, 0.77, 0.72, 0.008, 0.045, 0.1, amber)
        end
    end
end

-- A sheet of plastic bent over each rear wheel, with a rolled edge. Flaps hang behind it.
local function mudguards(g, sheet, spec, level)
    local rows, count = {}, level == 0 and 24 or 10
    local r = spec.radius + 0.07
    local profile = level == 0 and {{0.72,0}, {1.065,0}, {1.08,0.008}, {1.084,0.022}, {1.08,0.036}, {1.065,0.044}, {0.72,0.044}}
        or {{0.72,0}, {1.08,0}, {1.08,0.044}, {0.72,0.044}}
    for i = 0, count do
        local a = pi*(-0.08 + 1.16*i/count)
        rows[i+1] = {}
        for k, p in ipairs(profile) do
            rows[i+1][k] = {p[1], spec.radius + (r+p[2])*sin(a), spec.axle - (r+p[2])*cos(a)}
        end
    end
    sheet:grid(rows, black, true)
    for side = -1, 1, 2 do
        g:box(side*0.9, 0.32, spec.axle+r+0.02, 0.36, 0.3, 0.014, black)
        if level == 0 then g:box(side*0.62, 0.9, spec.axle, 0.5, 0.05, 0.06, iron) end
    end
end

-- The beam at the back catches cars that drive up. Lamps and the plate sit on it.
local function beam(g, spec, near)
    g:box(0, spec.plateY, 3.45, 2.16, 0.12, 0.09, iron)
    g:box(0, spec.plateY, spec.rearZ-0.006, 0.52, 0.116, 0.012, 0xfff8de)
    g:box(0, spec.plateY, spec.rearZ-0.018, 0.56, 0.15, 0.02, black)
    for side = -1, 1, 2 do
        g:box(side*0.42, 0.74, 3.3, 0.07, 0.42, 0.14, iron)
        g:box(side*0.84, spec.tailY, 3.49, 0.4, 0.155, 0.06, black)
        g:box(side*spec.tailX, spec.tailY, 3.513, 0.2, 0.115, 0.026, 0xa81f19)
        g:box(side*0.947, spec.tailY, 3.513, 0.1, 0.115, 0.026, amber)
        if near then
            g:box(side*1.015, spec.tailY, 3.513, 0.022, 0.115, 0.026, 0xdcdad2)
            g:box(side*0.749, spec.plateY, 3.497, 0.24, 0.06, 0.01, 0xc7312b)
            g:box(side*0.83, 0.8, 3.44, 0.06, 0.2, 0.05, iron)
        end
    end
end

return function(g, spec, level)
    local near, sheet = level == 0, Sheet.new(g)
    supplies(g, sheet, near)
    rails(g, near)
    mudguards(g, sheet, spec, level)
    beam(g, spec, near)
end
