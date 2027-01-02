local C = require("games.linden.scenery.traces.palette")
local face = require("games.linden.scenery.traces.paint").face
local Hatch = {}

-- A service window with a 1.24 m staff entrance at the rear. The counter top is at 1.08 m.
Hatch.parts = {
    {3.04,0.64,1.08, z=0.92},
    {0.16,2.2,2.52, x=-1.6}, {0.16,2.2,2.52, x=1.6},
    {0.9,0.14,2.52, x=-1.07, z=-1.03}, {0.9,0.14,2.52, x=1.07, z=-1.03},
}

function Hatch.draw(k, paint, trim)
    k:box(0,0.47,0.903, 3.04,1.02,0.38,paint)
    k:box(0,1.029,0.92, 3.04,0.102,0.64,C.pine)
    for s = -1, 1, 2 do
        k:box(1.6*s,1.23,0, 0.16,2.58,2.2,paint)
        k:box(1.07*s,1.23,-1.03, 0.9,2.58,0.14,paint)
        k:box(1.6*s,1.23,1.095, 0.192,2.58,0.102,trim)
    end
    k:box(0,2.48,0, 3.72,0.196,2.81,trim)
    if k.detail > 1 then return end
    k:box(0,2.36,0.79, 2.71,0.059,0.098,0x18ffdf88)
    k:box(0,0.101,1.105, 3.04,0.18,0.086,trim)
    if k.detail > 0 then return end
    for i = -4, 4 do
        face(k,i*0.326,0.571,1.101, 0.043,0.763,trim)
    end
    k:box(0,1.023,1.245, 3.03,0.066,0.022,trim)
    for s = -1, 1, 2 do
        k:box(0.644*s,1.178,-1.04, 0.131,2.404,0.183,trim)
    end
end

return Hatch
