local Materials = require("games.linden.scenery.materials")
local Lamps = require("games.linden.scenery.buildings.terrace.lamps")
local Details = {}

-- A recessed copper penthouse with a brick parapet on each office block.
function Details.attic(k, p)
    local y = p.eave
    k:box(0, y+0.093, 0, p.w+0.46, 0.263, p.d+0.22, p.wall)
    k:box(0, y+0.789, -0.46, p.w-1, 1.24, p.d-2.14, p.roof)
    k:box(0, y+1.436, -0.46, p.w-0.72, 0.178, p.d-1.85, k.slate)
    if k.detail > 1 then return end
    k:panel(0, y+0.767, p.d/2-1.49, p.w-1.75, 0.751, k.glass)
    for i = -2, 2 do
        k:panel(i*(p.w-1.75)/6, y+0.767, p.d/2-1.44, 0.106, 0.846, p.stone)
    end
    k:box(p.w*0.21, y+1.74, -1.42, 1.27, 0.63, 1.08, Materials.concrete + 0x715f55)
end

local function railing(k, p, x, y, z, w)
    k:box(x, y, z+0.411, w, 0.161, 1.008, p.stone)
    k:box(x, y+0.974, z+0.819, w, 0.096, 0.089, k.iron)
    k:box(x, y+0.202, z+0.819, w, 0.065, 0.073, k.iron)
    for s = -1, 1, 2 do
        k:box(x+s*(w/2-0.05), y+0.974, z+0.387, 0.091, 0.095, 0.84, k.iron)
    end
    local n = k.detail == 0 and math.floor(w*4.9) or 4
    for i = 0, n do
        k:panel(x+(w-0.08)*(i/n-0.5), y+0.513, z+0.832, 0.057, 0.908, k.iron)
    end
end

-- An iron loading jib and a hanging chain mark the old warehouses.
local function winch(k, p, z)
    local y = p.eave - 0.26
    k:box(0, y, z+0.94, 0.198, 0.216, 2.37, k.iron)
    k:tube(0,y-1.35,z+0.056, 0,y,z+1.76, 0.067,0.067,6, k.iron)
    k:box(0, y-1.36, z+1.941, 0.053, 2.77, 0.053, k.iron)
    k:tube(-0.15,y-2.59,z+1.941, 0.15,y-2.59,z+1.941, 0.157,0.157,9, 0xbd763e)
    for s = -1, 1, 2 do
        k:box(s*p.w*0.384, p.eave/2, z+0.056, 0.295, p.eave, 0.281, p.wall)
    end
end

local function bay(k, p, z)
    local w = p.w*0.36
    local x = p.w*(k.b.seed%2 == 0 and 0.195 or -0.195)
    local h = p.eave-4.348
    k:box(x, 4.14+h/2, z+0.347, w, h, 0.98, p.stone)
    for floor = 2, k.b.floors do
        local y = 5.61+(floor-2)*3.05
        k:window(x, y, z+0.84, w*0.745, 1.92, k.glass)
        k:box(x, y-1.419, z+0.46, w+0.2, 0.19, 1.098, k.trim)
        for s = -1, 1, 2 do
            k:panel(x+s*(w/2+0.03), y, z+0.449, 0.483, 1.89, k.glass, true)
        end
    end
    k:box(x, p.eave-0.092, z+0.55, w+0.34, 0.244, 1.203, k.slate)
end

function Details.front(k, p)
    local b, z = k.b, p.d/2
    if b.name then Lamps.draw(k, p) end
    if p.freight then
        winch(k, p, z)
    elseif b.style == "kontor" then
        local count = math.max(3, math.floor(p.w/2.63 + 0.5))
        for i = 1, count-1 do
            k:box((i/count-0.5)*p.w, (p.eave+4)/2, z+0.031, 0.273, p.eave-4, 0.371, p.wall)
        end
    elseif b.style == "bay" and b.seed%3 ~= 0 then
        bay(k, p, z)
    elseif b.style == "timber" or b.style == "coast" or b.style == "bay" then
        for floor = 2, b.floors do
            railing(k, p, 0, 4.34+(floor-2)*3.05, z, p.w*(b.style == "timber" and 0.9 or 0.56))
        end
    end
end

return Details
