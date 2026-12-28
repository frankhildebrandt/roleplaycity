local Panels = require("games.linden.vehicles.utility.panels")
local Curves = require("games.linden.vehicles.utility.curves")
local quad = require("games.linden.vehicles.surfaces").quad
local Profiles = {}
local trim = 0x202c33

-- Close the front and back ends of a symmetric sweep, one half at a time.
local function close(g, side, row, color, front)
    local _, y, z = unpack(row[1])
    for i = 1, #row-1 do
        local a, b = row[i], row[i+1]
        if (side > 0) == front then a,b = b,a end
        g:triangle(0,y,z, side*a[1],a[2],z, side*b[1],b[2],z, color)
    end
end

local function span(g, a, b, color)
    quad(g, a, {-a[1],a[2],a[3]}, {-b[1],b[2],b[3]}, b, color)
end

-- Follow the entire roof bow so the top window gasket cannot separate from the headliner.
local function liner(g, side, row, last, tail)
    local x,y,z = unpack(row[1])
    local edge = {x-0.013,y-0.029,z}
    row.liner = edge
    if last then
        Panels.side(g, side, last.liner,last[1],row[1],edge, trim)
        if side > 0 then span(g, edge, last.liner, trim) end
    elseif side > 0 then
        span(g, edge, row[1], trim)
    end
    if tail and side > 0 then span(g, row[1], edge, trim) end
end

-- Stations give Z, shoulder width, sill height and optional bonnet or tailgate height.
-- Missing centre heights leave the passenger compartment and load bed open.
function Profiles.body(g, car, level, paint, stations)
    local samples = Curves.samples(car, level, stations)
    local n = level == 0 and car.shoulderSteps or level == 1 and 2 or 1
    for side = -1, 1, 2 do
        local last
        for i, p in ipairs(samples) do
            local z, x, y, center = unpack(p)
            local edge = p.edge or car.stripeX - math.max(0, math.abs(z) - car.bodyZ + car.bevel)
            local row = {{edge,car.belt,z}}
            for j = 1, n do
                local u,v = Curves.shoulder(car, edge, x, y, j/n)
                row[#row+1] = {u,v,z}
            end
            if center then
                if level == 0 then row[#row+1] = {x*0.71,center+0.013,z} end
                row[#row+1] = {0,center,z}
            end
            if last then
                for j = 1, math.min(#row, #last)-1 do
                    Panels.side(g, side, last[j], last[j+1], row[j+1], row[j], paint)
                end
            else
                close(g, side, row, paint, true)
            end
            if i == #samples then close(g, side, row, paint, false) end
            last = row
        end
    end
end

-- Leave a flat patch at the crown for a taxi sign or light bar.
function Profiles.roof(g, car, level, color, stations)
    local samples = Curves.samples(car, level, stations, true)
    local n = level == 0 and car.shoulderSteps+1 or level == 1 and 2 or 1
    local radius = level == 2 and 0.095 or 0.15
    for side = -1, 1, 2 do
        local last
        for i, p in ipairs(samples) do
            local z, x, y, top = unpack(p)
            local row = {{x,y,z}}
            for j = 1, n do
                local t = j*math.pi/(2*n)
                row[#row+1] = {x-radius*(1-math.cos(t)), y+(top-y)*math.sin(t), z}
            end
            row[#row+1] = {0,top,z}
            if level < 2 then liner(g, side, row, last, i == #samples) end
            if last then
                for j = 1, #row-2 do
                    Panels.side(g, side, last[j], last[j+1], row[j+1], row[j], color)
                end
                if side == 1 then
                    span(g, last[#last-1], row[#row-1], color)
                end
            else
                close(g, side, row, color, true)
            end
            if i == #samples then close(g, side, row, color, false) end
            last = row
        end
    end
end

return Profiles
