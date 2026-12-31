local M = require("games.linden.scenery.materials")
local sin, cos = math.sin, math.cos
local Residue = {}
local oil = M.asphalt + 0x354341

-- A ragged fringe shares vertices with the stain, even where salt dries to a narrow rim.
function Residue.patch(k, x, y, z, rx, rz, color, rim, seed)
    seed = seed or 13*x + 17*z
    local count = math.max(8, math.ceil(40*math.max(rx, rz)))
    local function point(i)
        local a = i * 2*math.pi/count
        local r = 0.78 + 0.10*sin(3*a+seed) + 0.07*sin(5*a-seed) + 0.03*cos(11*a+seed)
        local u, v = rx*r*cos(a), rz*r*sin(a)
        local f = rim and 0.86 + 0.09*sin(4*a+seed) or 1
        return x+u, z+v, x+u*f, z+v*f
    end
    local a, b, u, v = point(0)
    for i = 1, count do
        local c, d, p, q = point(i % count)
        k:tri(x,y,z, p,y,q, u,y,v, color)
        if rim then
            k:tri(u,y,v, p,y,q, c,y,d, rim)
            k:tri(u,y,v, c,y,d, a,y,b, rim)
        end
        a, b, u, v = c, d, p, q
    end
end

-- A fresh drip sits beyond the darker oil that has soaked into the asphalt.
function Residue.spill(k, x, z, r)
    Residue.patch(k, x,0.017,z, r,r*0.68, oil,M.asphalt+0x505957)
    Residue.patch(k, x+r*1.07,0.017,z+r*0.46, r*0.27,r*0.17, oil)
end

-- Dried needles fall in pairs, with shorter gatherings in the lee of the grate.
function Residue.needles(k, x, z, count)
    local seed = 13*x + 17*z
    Residue.patch(k, x,0.016,z, count*0.059,0.127, M.soil+0x604e36,M.soil+0x6d614b)
    for i = -count, count do
        local u, v = x+i*0.058, z+0.073*sin(5*i+seed)
        local half = 0.039 + 0.011*cos(2*i+seed)
        local pair = k:at(u,0.018+i%2*0.002,v, 47*i+31*seed)
        pair:tri(-half,0,0, -half,0,0.005, half,0,0.017, 0xbe8d47)
        pair:tri(-half,0,-0.005, -half,0,0, half*0.84,0,-0.013, 0x99713b)
    end
end

return Residue
