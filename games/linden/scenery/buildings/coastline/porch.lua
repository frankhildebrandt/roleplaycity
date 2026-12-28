local Joinery = require("games.linden.scenery.buildings.coastline.joinery")
local Porch = {}
local white, stone = Joinery.white, Joinery.stone

local function lantern(k, x, z)
    local s = z > 0 and 1 or -1
    local at = z+s*0.23
    k:box(x, 2.094, z+s*0.103, 0.069, 0.426, 0.249, k.iron)
    k:box(x, 2.059, at, 0.172, 0.269, 0.164, 0x18ffd594)
    k:box(x, 1.918, at, 0.202, 0.052, 0.194, k.iron)
    k:tube(x, 2.181, at, x, 2.314, at, 0.186,0.041, 4, k.iron)
end

local function transom(k, x, z)
    k:box(x, 2.422, z+0.068, 1.465, 0.26, 0.191, white)
    k:panel(x, 2.421, z+0.182, 1.198, 0.183, k.glass)
    for i = -1, 1 do k:panel(x+i*0.296, 2.42, z+0.208, 0.046, 0.184, white) end
end

local function pediment(k, x, z)
    for s = -1, 1, 2 do
        k:box(x+s*0.766, 1.257, z+0.12, 0.177, 2.546, 0.212, white)
        k:box(x+s*0.766, 2.465, z+0.109, 0.266, 0.145, 0.298, stone)
        k:box(x+s*0.513, 2.803, z+0.161, 1.136, 0.104, 0.366, white, -s*0.403)
    end
    k:box(x, 2.562, z+0.133, 2.039, 0.113, 0.35, stone)
    k:tri(x-1.024,2.574,z+0.23, x+1.024,2.574,z+0.23, x,3.014,z+0.23, white)
end

-- Recess the entrance into the central bay. Its masonry continues through the eaves.
function Porch.cross(k, p)
    local w = math.min(3.51, p.w*0.248)
    local z = p.d/2
    local low, top = 2.558, p.eave+0.169
    k:box(0, (top+low)/2, z+0.149, w-0.058, top-low, 0.384, p.wall)
    if k.detail < 2 then
        local pier = w/2-0.881
        for s = -1, 1, 2 do
            k:box(s*(0.843+pier/2), 1.245, z+0.15, pier, 2.63, 0.367, p.wall)
            if k.detail == 0 then
                k:box(s*0.827, 1.247, z+0.222, 0.145, 2.615, 0.268, white)
                k:box(s*(0.84+pier/2), 0.205, z+0.154, pier+0.062, 0.484, 0.438, stone)
            end
        end
        k:box(0, 2.576, z+0.176, w+0.028, 0.101, 0.402, white)
    end
    return w
end

function Porch.door(k, x, z, p, front)
    local fan = front and p.form == "hip"
    Joinery.door(k, x, z, p.paint, false, fan)
    if k.detail > 0 then return end
    if front then
        if not fan then transom(k, x, z) end
        if p.form == "cape" then pediment(k, x, z) end
        if fan or p.form == "cape" then lantern(k, x+0.993, z) end
    else
        lantern(k, x-1.024, z)
        k:box(x, 2.399, z-0.124, 1.797, 0.094, 0.583, k.slate, 0, -0.164)
    end
end

return Porch
