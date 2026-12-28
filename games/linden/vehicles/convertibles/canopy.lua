local Panels = require("games.linden.vehicles.convertibles.panels")
local seal = 0x222c34

-- Work in hinge space, rounding the panel into its two side rails.
local function rib(t, length, level)
    local z = (t-1)*length
    local arch = t*(1-t)
    local w = 0.703-0.008*t+0.064*arch
    local y = 0.064+0.008*t+0.086*arch
    if level == 0 and t == 0 then w, y = w-0.012, y-0.014 end
    local row = {{0,y-0.037,z}, {w-0.075,y-0.048,z}, {w-0.01,0,z}}
    local rise = 0.012+0.028*arch
    local count = level == 0 and 4 or 2
    for i = 0, count do
        local a = i*math.pi/(2*count)
        row[#row+1] = {w-0.066*(1-math.cos(a)), rise+(y-rise-0.012)*math.sin(a), z}
    end
    row[#row+1] = {0,y,z}
    return row
end

local function brim(g, row, front, color)
    for i = 3, #row do
        local a, b = row[i], row[i%#row+1]
        if front then Panels.triangle(g, row[2], b, a, color)
        else Panels.triangle(g, row[2], a, b, color) end
    end
end

local function seam(row)
    local x, y, z = unpack(row[#row-1])
    return {{x-0.008,y+0.003,z},{x-0.019,y+0.003,z}}
end

return function(g, model, level, accent)
    local length = model.joint - model.header
    if level == 2 then return g:box(0,0.044,-length/2, 1.407,0.086,length,accent) end
    local last = rib(0, length, level)
    brim(g, last, true, accent)
    local steps = level == 0 and {0.025,0.21,0.43,0.55,0.8,1} or {0.5,1}
    for _, t in ipairs(steps) do
        local row = rib(t, length, level)
        for i = 2, #row do
            Panels.quad(g, last[i-1], last[i], row[i], row[i-1], i <= 3 and seal or accent)
        end
        if level == 0 then Panels.join(g, seam(last), seam(row), model.sport and 0x536076 or 0xcab17e) end
        last = row
    end
    brim(g, last, false, accent)
    if level == 0 then
        for side = -1, 1, 2 do
            g:box(side*0.673,0.003,-length/2, 0.043,0.031,length,seal)
        end
    end
end
