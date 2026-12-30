local Materials = require("games.linden.scenery.materials")
local wood, grip, tape = Materials.planks + 0xb98a54, 0x23272b, 0x2f3438
local steel, dark, red = Materials.iron + 0x9aa4a8, Materials.iron + 0x343b40, Materials.lacquer + 0xa8302a
local ochre, cream = 0x5f4a1e, 0xf1e2b8
local Models = {}
local cache = {}

-- Two rings in the house colours of the maker, Thornvane.
local function band(g, y, radius, sides)
    g:tube(0, y, 0, 0, y + 0.022, 0, radius, radius, sides, ochre)
    g:tube(0, y + 0.022, 0, 0, y + 0.028, 0, radius, radius, sides, cream)
end

-- The origin lies in the closed right hand. +Y leaves it at the thumb, -Z points where the knuckles point.
function Models.knife(g)
    g:box(0, 0, 0, 0.021, 0.112, 0.029, grip)
    g:box(0, -0.058, 0, 0.023, 0.007, 0.033, steel)
    g:box(0, 0.060, -0.002, 0.024, 0.009, 0.046, steel)
    g:box(0, 0.124, 0, 0.0034, 0.120, 0.029, steel)
    for _, side in ipairs({-1, 1}) do
        local x, back, edge, tip = side * 0.0017, 0.0145, -0.0145, 0.238
        if side > 0 then g:triangle(x, 0.184, back, x, 0.184, edge, x, tip, 0.010, steel)
        else g:triangle(x, 0.184, edge, x, 0.184, back, x, tip, 0.010, steel) end
    end
    g:triangle(-0.0017, 0.184, -0.0145, -0.0017, 0.238, 0.010, 0.0017, 0.184, -0.0145, steel)
    g:triangle(0.0017, 0.184, -0.0145, -0.0017, 0.238, 0.010, 0.0017, 0.238, 0.010, steel)
end

function Models.bat(g)
    local rings = {{-0.176, 0.024}, {-0.162, 0.025}, {-0.150, 0.0135}, {0.02, 0.0125}, {0.16, 0.0155},
                   {0.33, 0.0240}, {0.46, 0.0310}, {0.62, 0.0330}, {0.655, 0.0290}, {0.668, 0.0170}}
    for i = 2, #rings do
        local a, b = rings[i-1], rings[i]
        g:tube(0, a[1], 0, 0, b[1], 0, a[2], b[2], 16, i == 4 and tape or wood)
    end
    band(g, 0.165, 0.0172, 16)
end

-- A six-sided bar with a flat chisel below the hands and a forked hook at the other end.
function Models.crowbar(g)
    g:tube(0, -0.150, 0, 0, 0.360, 0, 0.0105, 0.0105, 6, red)
    g:box(0, -0.172, 0.002, 0.030, 0.052, 0.007, steel, 0, 0.12)
    band(g, 0.255, 0.0112, 6)
    local bend = {{0.360, 0}, {0.394, -0.008}, {0.417, -0.030}, {0.420, -0.060}, {0.404, -0.086}}
    for i = 2, #bend do
        local a, b = bend[i-1], bend[i]
        g:tube(0, a[1], a[2], 0, b[1], b[2], 0.0105, 0.0105, 6, red)
    end
    for _, side in ipairs({-1, 1}) do g:box(side * 0.009, 0.385, -0.104, 0.009, 0.050, 0.008, steel, 0, 0.72) end
end

function Models.pistol(g)
    local frame, slide = grip, dark
    g:box(0, -0.012, 0.004, 0.027, 0.104, 0.043, frame, 0, -0.24)
    g:box(0, -0.066, 0.018, 0.030, 0.010, 0.047, frame, 0, -0.24)
    g:box(0, 0.039, -0.050, 0.025, 0.017, 0.160, frame)
    g:box(0, 0.063, -0.046, 0.028, 0.031, 0.184, slide)
    g:tube(0, 0.064, -0.138, 0, 0.064, -0.143, 0.0068, 0.0068, 12, steel)
    g:tube(0, 0.064, -0.1431, 0, 0.064, -0.1434, 0.0046, 0.0046, 12, 0x07090a)
    g:box(0, 0.003, -0.063, 0.010, 0.005, 0.046, frame)
    g:box(0, 0.017, -0.087, 0.010, 0.032, 0.005, frame, 0, 0.25)
    g:box(0, 0.016, -0.043, 0.005, 0.024, 0.006, slide, 0, 0.30)
    g:box(0, 0.082, -0.131, 0.0035, 0.007, 0.006, slide)
    for _, side in ipairs({-1, 1}) do g:box(side * 0.007, 0.082, 0.038, 0.007, 0.007, 0.007, slide) end
    for i = 0, 4 do g:box(0, 0.063, 0.040 - i * 0.007, 0.0295, 0.024, 0.0028, frame) end
end

-- The flame stands in front of the muzzle for a few frames.
function Models.flash(g)
    local glow = 0x01ff9c4c
    g:tube(0, 0.064, -0.145, 0, 0.064, -0.205, 0.010, 0.030, 8, glow)
    g:tube(0, 0.064, -0.205, 0, 0.064, -0.330, 0.030, 0.002, 8, glow)
end

-- Upload each hand-held mesh once. Shops call the builders above to draw into their own room.
function Models.mesh(id)
    if not cache[id] then
        cache[id] = Geometry.new()
        Models[id](cache[id])
        cache[id]:upload()
    end
    return cache[id]
end

return Models
