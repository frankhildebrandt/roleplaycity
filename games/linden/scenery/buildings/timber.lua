local Materials = require("games.linden.scenery.materials")
local Timber = {}
local damp, stained = Materials.planks + 0x4c4231, Materials.planks + 0xa99976
local paint = Materials.planks + 0x75392e
local exposed = Materials.planks + 0x965e43

-- Join two finishes along the same edge, following the grain up the board.
local function split(k, bottom, top, upper)
    return function(x, y, z, u, v, w, lower)
        k:tri(x,bottom,z, u,bottom,w, u,v,w, lower)
        k:tri(x,bottom,z, u,v,w, x,y,z, lower)
        k:tri(x,y,z, u,v,w, u,top,w, upper)
        k:tri(x,y,z, u,top,w, x,top,z, upper)
    end
end

-- Carry the damp line around the small chamfers, starting above any concrete footing.
function Timber.post(k, x, y, z, w, h, d, color, sill)
    if k.detail > 0 then return k:box(x, y, z, w, h, d, color) end
    local low, top = y-h/2, y+h/2
    local foot = k.b.kind == "barn" and stained or damp
    local face = split(k, low, top, color)
    local left, right, back, front = x-w/2, x+w/2, z-d/2, z+d/2
    local line = (sill or low) + w*(1.12 + (x+z)%1*0.42)
    local frontLeft, frontRight = line-w*0.17, line+w*0.12
    local backLeft, backRight = line+w*0.21, line-w*0.25
    local cut = w*0.075
    local rim = {
        {left+cut,frontLeft,front}, {right-cut,frontRight,front},
        {right,frontRight,front-cut}, {right,backRight,back+cut},
        {right-cut,backRight,back}, {left+cut,backLeft,back},
        {left,backLeft,back+cut}, {left,frontLeft,front-cut},
    }
    for i, p in ipairs(rim) do
        local q = rim[i%#rim+1]
        face(p[1],p[2],p[3], q[1],q[2],q[3], foot)
    end
    local first = rim[1]
    for i = 2, #rim-1 do
        local p, q = rim[i], rim[i+1]
        k:tri(first[1],low,first[3], q[1],low,q[3], p[1],low,p[3], foot)
        k:tri(first[1],top,first[3], p[1],top,p[3], q[1],top,q[3], color)
    end
end

-- The lower boards lose their paint first, especially where wheels brush each leaf.
function Timber.gate(k, width, height, z)
    if k.detail > 0 then return k:panel(0, height/2, z, width, height, paint) end
    local seed, step = k.b.seed, width/16
    local face = split(k, 0, height, paint)
    local function edge(i)
        local offset = math.abs(i) == 8 and 0 or ((seed*(i+1) + i*i*7)%19-9)*0.01
        local x = i*step + offset
        local wheel = math.max(0, 0.22 - math.abs(math.abs(x)-1.05)*0.5)
        return x, 0.07 + wheel + (seed + i*i*7 + i*3)%17*0.009
    end
    local x, y = edge(-8)
    for i = -7, 8 do
        local u, v = edge(i)
        face(x, y, z, u, v, z, exposed)
        x, y = u, v
    end
end

return Timber
