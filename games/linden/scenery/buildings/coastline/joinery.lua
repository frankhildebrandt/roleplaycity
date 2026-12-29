local Materials = require("games.linden.scenery.materials")
local Joinery = {white = 0xfff6df, stone = 0xe9d9b8, brass = 0xe8b664}
local white, stone = Joinery.white, Joinery.stone
local panes = Materials.palette(Materials.glass, {0x496a78, 0x375364, 0x536e76, 0x476173})

function Joinery.glass(k, x, y, z)
    local pick = (math.floor(3.2*x + 5.3*y + z) + k.b.seed) % #panes + 1
    return k:windowColor(x, y, z, panes[pick])
end

local function shutters(k, x, y, z, w, h, paint)
    local s = z > 0 and 1 or -1
    for endX = -1, 1, 2 do
        local u = x + endX * (w/2 + 0.315)
        k:box(u, y, z+s*0.037, 0.35, h+0.18, 0.10, paint)
        for t = -1, 1, 2 do
            k:panel(u, y+t*h*0.26, z+s*0.105, 0.239, h*0.41, 0x233d40)
            k:panel(u, y+t*h*0.26, z+s*0.121, 0.21, h*0.36, paint)
            k:panel(u, y+t*h*0.39, z+s*0.14, 0.32, 0.045, k.iron)
        end
    end
end

-- The glass is a single outward face. A deep casing and projecting sill read from down the alley.
function Joinery.window(k, x, y, z, w, h, paint, flat)
    local s = z > 0 and 1 or -1
    local glass = Joinery.glass(k, x, y, z)
    if k.detail > 0 or flat then
        k:panel(x, y, z+s*0.04, w+0.25, h+0.23, white)
        k:panel(x, y, z+s*0.083, w, h, glass)
        if h > 1.2 or flat then k:panel(x, y, z+s*0.116, 0.071, h, white) end
        if k.detail == 0 then k:panel(x, y+h*0.15, z+s*0.134, w, 0.059, white) end
        return
    end
    k:box(x, y, z+s*0.038, w+0.225, h+0.21, 0.116, white)
    k:panel(x, y, z+s*0.114, w, h, glass)
    if h > 1.25 and (math.floor(x*7+y+z)+k.b.seed)%4 == 2 then
        k:panel(x, y+h*0.39, z+s*0.126, w, h*0.22, 0xd5c4aa)
    end
    k:panel(x, y, z+s*0.138, 0.064, h, white)
    k:panel(x, y+h*0.15, z+s*0.151, w, 0.054, white)
    if h > 1.2 then k:panel(x, y-h*0.18, z+s*0.151, w, 0.044, white) end
    k:box(x, y-h/2-0.125, z+s*0.094, w+0.36, 0.115, 0.296, stone)
    if paint then shutters(k, x, y, z, w, h, paint) end
end

-- A semicircular leaded fanlight above the captain's front door.
local function fanlight(k, x, y, z, paint)
    local cx, cy = 1, 0
    for i = 1, 10 do
        local a = i * math.pi / 10
        local u, v = math.cos(a), math.sin(a)
        k:tri(x,y,z, x+cx*0.635,y+cy*0.635,z, x+u*0.635,y+v*0.635,z, white)
        k:tri(x,y,z+0.018, x+cx*0.52,y+cy*0.52,z+0.018, x+u*0.52,y+v*0.52,z+0.018, k.glass)
        if i%2 == 0 and i < 10 then
            k:tri(x,y,z+0.035, x+u*0.52+0.023,y+v*0.52,z+0.035, x+u*0.52-0.023,y+v*0.52,z+0.035, white)
        end
        cx, cy = u, v
    end
    k:box(x, y, z+0.012, 1.64, 0.096, 0.118, paint)
end

function Joinery.door(k, x, z, paint, shop, fan)
    local s = z > 0 and 1 or -1
    local h, w = shop and 2.71 or 2.18, shop and 1.32 or 1.18
    k:box(x, h/2, z+s*0.046, w+0.27, h+0.25, 0.20, white)
    k:panel(x, h/2, z+s*0.176, w, h, paint)
    local glass = shop and 1.57 or 0.77
    local y = h - glass/2 - 0.17
    k:panel(x, y, z+s*0.198, w-0.26, glass, k.glass)
    if k.detail > 0 then return end
    k:panel(x, y, z+s*0.215, 0.052, glass, white)
    k:panel(x, y+glass*0.116, z+s*0.228, w-0.26, 0.052, white)
    for t = -1, 1, 2 do
        local u = x + t*w*0.219
        k:panel(u, 0.49, z+s*0.197, w*0.365, 0.52, k.iron)
        k:panel(u, 0.49, z+s*0.213, w*0.307, 0.44, paint)
    end
    -- Keep the tread at 14.7 cm and embed the downhill edge in the sloping apron.
    k:box(x, -0.023, z+s*0.258, w+0.42, 0.34, 0.38, stone)
    k:box(x+s*(w/2-0.082), 1.101, z+s*0.222, 0.078, 0.281, 0.108, Joinery.brass)
    if fan then
        k:panel(x, 0.978, z+0.21, 0.38, 0.086, Joinery.brass)
        fanlight(k, x, h+0.13, z+0.163, paint)
    end
end

return Joinery
