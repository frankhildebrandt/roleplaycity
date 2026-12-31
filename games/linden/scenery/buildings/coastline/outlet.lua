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

local function band(k, x, y, z, s, a, b, shift)
    local endX = x + (shift or 0)
    local ax, ay, az, bx, by, bz
    for i = 0, 8 do
        local point = circle[i%8]
        local u, v = s*point[1], point[2]
        local l, h, d = x+u*a[3], y+a[1]+v*a[4], z+s*(a[2]+v*a[5])
        local r, t, f = endX+u*b[3], y+b[1]+v*b[4], z+s*(b[2]+v*b[5])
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

-- A beveled escutcheon seats 2.5 mm into a shop pier. The raised upper shoulder
-- sheds water above the flattened lip, 78 mm down the jet at 133 mm height.
local inset = {
    {0.142, 0.116, 0.066, 0.039, 0},
    {0.14, 0.1235, 0.057, 0.036, 0, Materials.iron + 0x929481},
    {0.133, 0.128, 0.043, 0.025, 0, collar},
    {0.133, 0.126, 0.034, 0.018, 0, rim},
}

-- A recessed dark throat hides the uncut stone visible inside the hollow casting.
local function recess(k, x, y, z, s, back, depth)
    local h, d = y+back[1], z+s*back[2]
    local a, b = x+s*circle[7][1]*back[3], h+circle[7][2]*back[4]
    for i = 0, 7 do
        local point = circle[i]
        local u, v = x+s*point[1]*back[3], h+point[2]*back[4]
        k:tri(x,h,z+s*depth, a,b,d, u,v,d, throat)
        a, b = u, v
    end
end

-- The two legs of the folded iron strap enter the 80 mm ledge by 2 mm.
-- Its inside edge seats against the flats of the octagonal pipe.
local strap = {
    {-0.059,0.041, -0.059,0.036}, {0.017,0.041, 0.015,0.036}, {0.041,0.017, 0.036,0.015},
    {0.041,-0.017, 0.036,-0.015}, {0.017,-0.041, 0.015,-0.036}, {-0.059,-0.041, -0.059,-0.036},
}
local function clamp(k, x, z, side)
    local function point(p)
        return x+side*p[1], z+side*p[2], x+side*p[3], z+side*p[4]
    end
    local a, b, u, v = point(strap[1])
    local low, high = 0.396, 0.426
    for i = 2, #strap do
        local c, d, r, t = point(strap[i])
        k:tri(a,low,b, c,low,d, c,high,d, collar)
        k:tri(a,low,b, c,high,d, a,high,b, collar)
        k:tri(a,high,b, c,high,d, r,high,t, rim)
        k:tri(a,high,b, r,high,t, u,high,v, rim)
        k:tri(a,low,b, r,low,t, c,low,d, shaft)
        k:tri(a,low,b, u,low,v, r,low,t, shaft)
        if i == 2 or i == #strap then
            k:tri(u,low,v, r,high,t, r,low,t, shaft)
            k:tri(u,low,v, u,high,v, r,high,t, shaft)
        end
        a, b, u, v = c, d, r, t
    end
end

-- Stand clear of the cornices, then return to the original rain axis below the
-- ledge. Both offsets are fixed to the house while the mouth follows the grade.
local function coastal(k, x, y, z, s, top)
    local side = x < 0 and -1 or 1
    local stem = x+side*0.053
    local head = {top-y, 0, 0.04, 0, 0.04}
    local upper = {top-y-0.246, 0, 0.04, 0, 0.04, shaft}
    local lower = {0.36-y, 0, 0.04, 0, 0.04, shaft}
    local socket = {0.263, 0, 0.044, 0, 0.044, collar}
    band(k, x-side*0.037, y, z, s, head, upper, side*0.09)
    band(k, stem, y, z, s, upper, lower)
    band(k, stem, y, z, s, lower, socket, x-stem)
    for i = 3, 6 do band(k, x, y, z, s, bend[i-1], bend[i]) end
    recess(k, x, y, z, s, bend[6], 0.044)
    if s > 0 and k.b.kind == "frontage" then clamp(k, stem, z, side) end
end

return function(k, pipe, top, throughPost)
    local x, z, s = unpack(pipe)
    local y = pavement(k.b, x, z, s)
    if k.b.kind ~= "terrace" then return coastal(k, x, y, z, s, top) end
    throughPost = throughPost and y+0.103 >= -0.034 and y+0.181 <= 0.644
    local rows = throughPost and inset or bend
    local first = throughPost and {0.21, 0, 0.04, 0, 0.04, shaft} or bend[1]
    band(k, x, y, z, s, {top-y, 0, 0.04, 0, 0.04}, first)
    for i = 2, #rows do band(k, x, y, z, s, rows[i-1], rows[i]) end
    if throughPost then recess(k, x, y, z, s, rows[#rows], 0.121) end
end
