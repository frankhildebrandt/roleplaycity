local Material = require("games.linden.scenery.materials")
local Bed = require("games.linden.scenery.dives.bed")
local Quarry = {}
local iron, rust, ore = Material.iron+0x26373e, Material.iron+0xb65729, Material.rock+0x8b857a
local wood, yellow, paint = Material.planks+0x815438, 0xffc239, 0x177876
local slate = Material.palette(Material.rock, {0x555d64,0x697176,0x756963,0x7e8890,0x92908a})
local z = -4.43

Quarry.solids = {
    {-2.15,z,2.44,1.58,2.03}, {0.64,z,2.36,1.58,1.91}, {3.75,-4.53,1.82,2.17,4.67},
    {-6.1,-2.61,2.02,4.5,2.35}, {5.63,-1.47,2.22,2.03,1.93},
}

local function ledgeHeight(i)
    return 3.27+0.53*math.sin(14.55*i)
end

for i=-4,4 do
    local x, height = 1.77*i, ledgeHeight(i)
    table.insert(Quarry.solids, {x,-7.49,1.77,2.64,height})
    table.insert(Quarry.solids, {x,-8.19,1.77,2.06,height+2.015})
    table.insert(Quarry.solids, {x,-9.25,1.77,1.72,height+3.21})
end

local function ledges(k)
    for i=-4,4 do
        local x = 1.77*i
        local height = ledgeHeight(i)
        k:box(x,height/2-0.18,-7.49, 1.763,height+0.36,2.64,slate[i%5+1])
        k:box(x,height+0.99,-8.19, 1.756,2.05,2.06,slate[(i+2)%5+1])
        k:box(x,height+2.55,-9.25, 1.74,1.32,1.72,slate[(i+1)%5+1])
        k:box(x,1.46,-6.158, 1.739,0.076,0.08,ore)
        Bed.kelp(k,x,height-0.12,-6.83,1.19,i+6)
        if i%2 == 0 then Bed.rock(k,x,-5.95,2.11,1.12,1.27,i+6) end
    end
    for i=1,7 do
        local x = (-1)^i*(5.17+0.37*(i%3))
        Bed.rock(k,x,2.42-i,2.9,1.4+(i%3)*0.46,2.17,i)
        Bed.kelp(k,x+0.87,0,2.8-i,1.44,i)
    end
end

local function track(k)
    for i=-11,11 do k:box(i*0.68,0.085,z, 0.24,0.23,1.9,wood) end
    for s=-1,1,2 do
        local v = z+s*0.61
        k:box(-0.2,0.22,v, 15.63,0.065,0.19,iron)
        k:box(-0.2,0.29,v, 15.63,0.12,0.087,rust)
        k:box(-0.2,0.37,v, 15.63,0.055,0.14,iron)
        k:tube(5.62,0.36,v, 6.42,1.26,v, 0.114,0.114,5,rust)
    end
    k:box(6.32,1.2,z, 0.25,0.34,2.04,yellow)
end

local function wagon(k,x,loaded)
    local color = loaded and rust or paint
    k:box(x,0.84,z, 2.45,0.21,1.46,iron)
    k:box(x,1.05,z, 2.18,0.18,1.12,color)
    for side=-1,1,2 do
        for sign=-1,1,2 do
            local u = x+sign*0.76
            k:tube(u,0.66,z+side*0.52, u,0.66,z+side*0.74, 0.27,0.27,10,iron)
            k:tube(u,0.66,z+side*0.74, u,0.66,z+side*0.79, 0.114,0.114,8,rust)
            k:box(u,1.45,z+side*0.63, 0.1,0.94,0.09,iron)
        end
        k:box(x+side*1.08,1.45,z, 0.115,0.91,1.21,color)
        k:box(x,1.45,z+side*0.58, 2.13,0.81,0.11,color)
        k:box(x,1.86,z+side*0.61, 2.35,0.104,0.15,iron)
        k:box(x,1.49,z+side*0.642, 0.37,0.065,0.025,yellow)
    end
    if not loaded then return end
    for i=1,15 do
        local u,v = x+(i%5-2)*0.39,z+(i%3-1)*0.34
        k:tube(u,1.41,v, u+0.09,1.95+0.17*math.sin(i*17),v+0.04, 0.34,0.19,6,slate[i%5+1])
    end
end

local function derrick(k)
    for sign=-1,1,2 do
        Bed.beam(k,3.7+sign*0.98,0,-3.36, 3.78,4.67,-4.43, 0.26,0.26,wood)
        Bed.beam(k,3.7+sign*0.83,0,-5.92, 3.78,4.67,-4.43, 0.24,0.21,wood)
    end
    Bed.beam(k,3.84,2.56,-4.4, 1.45,4.72,-2.47, 0.25,0.21,yellow)
    k:tube(3.78,4.53,-4.43, 1.45,4.72,-2.47, 0.041,0.041,6,iron)
    k:tube(1.45,4.69,-2.57, 1.45,4.69,-2.36, 0.31,0.31,10,rust)
    k:tube(1.23,4.71,-2.43, 1.23,2.25,-2.43, 0.039,0.039,6,iron)
    k:tube(1.23,2.34,-2.43, 1.23,2.05,-2.43, 0.154,0.084,7,yellow)
    k:tube(1.23,2.12,-2.43, 1.23,1.83,-2.43, 0.05,0.05,6,rust)
    k:tube(1.23,1.83,-2.43, 1.06,1.89,-2.43, 0.06,0.04,6,rust)
    k:tube(1.06,1.89,-2.43, 1.03,2.01,-2.43, 0.04,0.01,6,rust)
end

-- A painted seven survives above the winch. Rails, payload and empty wagon mark the direction of work.
function Quarry.draw(k)
    ledges(k)
    track(k)
    wagon(k,-2.15,true)
    wagon(k,0.64,false)
    derrick(k)
    k:box(-3.48,2.63,-6.11, 1.09,1.29,0.156,yellow)
    k:box(-3.48,3.01,-6, 0.66,0.144,0.102,iron)
    Bed.beam(k,-3.2,3.06,-6, -3.64,2.19,-6, 0.159,0.092,iron)
end

return Quarry
