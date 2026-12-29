local Materials = require("games.linden.scenery.materials")
local Chassis = require("games.linden.vehicles.chassis")
local Surfaces = require("games.linden.vehicles.surfaces")
local Interior = require("games.linden.vehicles.interior")
local trim = require("games.linden.vehicles.trim")
local Wheels = require("games.linden.vehicles.wheels")
local shell, quad = Surfaces.shell, Surfaces.quad
local rubber, glass = 0x243136, 0x1550707c
local coats = Materials.palette(Materials.lacquer, {
    {0x168083, 0xf3e7c7}, {0xcc5032, 0xeee2be}, {0xeaa53d, 0x284651}, {0x415b9a, 0xd8ded2},
})

-- Close the recessed wheel wells so daylight stays out when a tyre drops.
local function arch(g, side, z, paint, count)
    local last, lip, inside, top
    for i = 0, count do
        local a = i * math.pi / count
        local dy, dz = math.sin(a), -side*math.cos(a)
        local y = Chassis.radius
        local edge = {side*0.888, y+0.407*dy, z+0.407*dz}
        local rim = {side*0.912, y+0.367*dy, z+0.367*dz}
        local back = {side*0.48, rim[2], rim[3]}
        local high = {edge[1], 0.75, edge[3]}
        if last then
            quad(g, last, top, high, edge, paint)
            quad(g, lip, last, edge, rim, rubber)
            quad(g, inside, lip, rim, back, 0x151d21)
            g:triangle(back[1],y,z, inside[1],inside[2],inside[3], back[1],back[2],back[3], 0x151d21)
        end
        last, lip, inside, top = edge, rim, back, high
    end
end

local function base(g, paint, near)
    g:box(0, 0.235, 0, 0.97, 0.129, 3.64, rubber)
    g:box(0, 0.214, 0, 1.704, 0.07, 1.646, rubber)
    for s = -1, 1, 2 do
        local x = s*0.836
        g:box(x, 0.495, 0, 0.104, 0.51, 1.646, paint)
        g:box(x, 0.225, 0, 0.122, 0.057, 1.656, rubber)
        g:box(s*0.807, 0.84, 0.298, 0.054, 0.205, 2.45, rubber)
        for endSign = -1, 1, 2 do
            arch(g, s, endSign*Chassis.axle, paint, near and 22 or 8)
        end
        g:box(0, 0.497, s*1.775, 1.776, 0.506, 0.276, paint)
        g:box(0, 0.506, s*1.916, 1.595, 0.464, 0.041, paint)
    end
    shell(g, {
        {0.75, 0.888, -1.936, 1.936, 0.062},
        {0.802, 0.899, -1.92, 1.934, 0.096, paint},
        {0.844, 0.86, -1.83, 1.879, 0.122, paint},
        {0.942, 0.823, -0.981, 1.703, 0.104, paint},
    }, nil, near and 6 or 2)
end

-- Keep the windscreen and side windows open to the driver and the first-person camera.
local function cabin(g, paint, roof, near)
    for side = -1, 1, 2 do
        local x, top = side*0.8, side*0.712
        g:box(side*0.822, 0.951, 0.363, 0.059, 0.042, 2.491, rubber)
        g:tube(x,0.939,-0.922, top,1.52,-0.434, 0.058,0.052,6,paint)
        g:tube(x,0.939,1.564, top,1.508,1.31, 0.108,0.093,6,paint)
        g:box(side*0.758, 1.224, 0.225, 0.073, 0.579, 0.093, rubber, 0, 0, side*0.15)
        g:box(x, 0.965, 0.365, 0.074, 0.026, 2.4, glass)
        if near then
            g:tube(x,0.958,1.022, top,1.507,0.934, 0.029,0.03,5,rubber)
            g:tube(x*0.952,0.938,-0.925, top*0.955,1.52,-0.439, 0.039,0.035,5,rubber)
            local a, b = {x,0.965,1.02}, {top,1.508,0.934}
            local c, d = {top,1.508,1.314}, {x,0.965,1.563}
            if side > 0 then quad(g, a,b,c,d,glass) else quad(g, d,c,b,a,glass) end
        end
    end
    g:box(0, 0.961, 1.602, 1.53, 0.091, 0.164, paint, 0, -0.4)
    g:box(0, 1.469, -0.49, 1.426, 0.079, 0.019, glass, 0, 0.706)
    g:box(0, 1.474, 1.328, 1.394, 0.066, 0.022, glass, 0, -0.41)
    shell(g, {
        {1.495, 0.739, -0.495, 1.388, 0.067},
        {1.542, 0.756, -0.516, 1.415, 0.078, rubber},
        {1.595, 0.714, -0.449, 1.356, 0.134},
        {1.622, 0.581, -0.316, 1.262, 0.159},
    }, roof, near and 6 or 2)
    Interior.build(g, near)
end

local function distant(g, paint, roof)
    shell(g, {{0.22,0.867,-1.936,1.936,0.12}, {0.79,0.89,-1.929,1.929,0.14},
              {0.95,0.83,-0.98,1.7,0.13}, {1.52,0.729,-0.482,1.38,0.114,glass},
              {1.613,0.69,-0.427,1.344,0.154,roof}}, paint)
    for side = -1, 1, 2 do
        g:box(side*0.608, 0.645, -1.943, 0.291, 0.173, 0.044, 0xdde8e7)
        g:box(side*0.687, 0.69, 1.94, 0.197, 0.21, 0.047, 0xc33829)
    end
end

return function(g, model, level, colour, contrast, custom)
    local paint, roof = colour or coats[model][1], contrast or coats[model][2]
    local near, far = level == 0, level == 2
    if far then
        distant(g, paint, roof)
    else
        base(g, paint, near)
        cabin(g, paint, roof, near)
        trim(g, paint, roof, near)
    end
    if not near and not custom then Wheels.fixed(g, far) end
end
