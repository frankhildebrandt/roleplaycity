local Materials = require("games.linden.scenery.materials")
local Terrain = require("games.linden.island.terrain")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local shaft = Materials.iron + 0x31464b
local collar = Materials.iron + 0x505c5b
local rim = Materials.iron + 0x8d8a76
local throat = Materials.iron + 0x1d2829

-- Use the same pavement sample as runoff/spouts. A tile holds the original plot
-- behind its local coordinates. Standalone models use their own level floor.
local function pavement(b, x, z, s)
    local mt = getmetatable(b)
    local plot = mt and mt.__index or b
    if not (plot.street or plot.style) then return 0 end
    z = z + 0.25*s
    if b.yaw == 90 then x, z = Frame.place(x,z) end
    return Terrain.height(plot.x+b.facing*x, plot.z+b.facing*z) - b.y
end

-- Sweep the same octagonal section around the bend and back into the bore.
-- Each row gives the centre height, projection, radius and the up/out components
-- of the second radius. Turning both horizontal axes preserves the winding.
local circle = {}
for i = 0, 7 do
    local angle = math.pi*(i+0.5)/4
    circle[i] = {math.cos(angle),math.sin(angle)}
end

local function band(k, x, y, z, s, a, b)
    local ax, ay, az, bx, by, bz
    for i = 0, 8 do
        local point = circle[i%8]
        local u, v = s*point[1], point[2]
        local l, h, d = x+u*a[3], y+a[1]+v*a[4], z+s*(a[2]+v*a[5])
        local r, t, f = x+u*b[3], y+b[1]+v*b[4], z+s*(b[2]+v*b[5])
        if i > 0 then
            k:tri(ax,ay,az, l,h,d, r,t,f, b[6])
            k:tri(ax,ay,az, r,t,f, bx,by,bz, b[6])
        end
        ax, ay, az, bx, by, bz = l, h, d, r, t, f
    end
end

-- The quarter bend starts 50 mm above the jet. The rolled edge ends on its origin.
local bend = {
    {0.269, 0, 0.04, 0, 0.04, shaft},
    {0.263, 0, 0.044, 0, 0.044, rim},
    {0.22, 0, 0.044, 0, 0.044, collar},
    {0.184645, 0.014645, 0.044, 0.031113, 0.031113, shaft},
    {0.17, 0.05, 0.044, 0.044, 0, shaft},
    {0.17, 0.048, 0.033, 0.033, 0, rim},
    {0.184645, 0.014645, 0.033, 0.023335, 0.023335, throat},
    {0.22, 0, 0.033, 0, 0.033, throat},
}

-- A coastal corner has only 9 mm of clearance in front of the projecting plinth.
local shallow = {0.17, 0.044, 0.032, 0.032, 0, throat}

-- The pipe runs inside a stone shop pier. Only its flattened end clears the stone,
-- 78 mm down the jet, where gravity has already lowered its centre to 133 mm.
local inset = {
    {0.134, 0.114, 0.043, 0.025, 0},
    {0.133, 0.128, 0.043, 0.025, 0, collar},
    {0.133, 0.126, 0.034, 0.018, 0, rim},
    {0.134, 0.121, 0.034, 0.018, 0, throat},
}

-- A recessed dark throat hides the uncut stone visible inside the hollow casting.
local function recess(k, x, y, z, s, back)
    local h, d = y+back[1], z+s*back[2]
    local a, b = x+s*circle[7][1]*back[3], h+circle[7][2]*back[4]
    for i = 0, 7 do
        local point = circle[i]
        local u, v = x+s*point[1]*back[3], h+point[2]*back[4]
        k:tri(x,h,d, a,b,d, u,v,d, throat)
        a, b = u, v
    end
end

return function(k, pipe, top, throughPost)
    local x, z, s = unpack(pipe)
    local y = pavement(k.b, x, z, s)
    throughPost = throughPost and y+0.108 >= -0.034 and y+0.159 <= 0.644
    local rows = throughPost and inset or bend
    local first = throughPost and {0.21, 0, 0.04, 0, 0.04, shaft} or bend[1]
    band(k, x, y, z, s, {top-y, 0, 0.04, 0, 0.04}, first)
    local coast = k.b.kind ~= "terrace"
    local last = coast and 6 or #rows
    for i = 2, last do band(k, x, y, z, s, rows[i-1], rows[i]) end
    if coast then band(k, x, y, z, s, rows[last], shallow) end
    if throughPost or coast then recess(k, x, y, z, s, coast and shallow or rows[last]) end
end
