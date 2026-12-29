local M = require("games.linden.scenery.materials")
local hull, rail, keel = M.iron + 0x20343c, 0x20292d, M.iron + 0x774338
local cabin, sash, amber = M.iron + 0xd7d3bf, 0x586365, 0xc07b33
local glass = M.glass + 0x344653
local sections = {
    {-14.6, 0.3, 2.64}, {-12.5, 2.87, 2.34}, {-9, 4.12, 2.14}, {-5.6, 4.35, 2},
    {6.1, 4.35, 2}, {10.5, 3.8, 2.17}, {13.1, 2.85, 2.28},
}

-- Sections run bow to stern. Leave the rubbing strake clear at the boarding door.
local function shell(k)
    for i = 2, #sections do
        local x, a, h = unpack(sections[i-1])
        local u, b, j = unpack(sections[i])
        k:tri(x,h,a, u,j,b, u,j,-b, sash)
        k:tri(x,h,a, u,j,-b, x,h,-a, sash)
        for side = -1, 1, 2 do
            local l, y, z, r, v, w = x, h, a, u, j, b
            if side == -1 then l,y,z,r,v,w = u,j,-b,x,h,-a end
            k:tri(l,-0.45,z*0.83, r,-0.45,w*0.83, r,v,w, hull)
            k:tri(l,-0.45,z*0.83, r,v,w, l,y,z, hull)
            k:tube(l,y-0.18,z, r,v-0.18,w, 0.14,0.14,6,rail)
            if k.detail < 2 and (i ~= 5 or side == -1) then
                k:tube(l,y,z, l,y+1,z, 0.045,0.045,4,cabin)
                k:tube(l,y+1,z, r,v+1,w, 0.046,0.046,4,cabin)
                k:tube(l,y+0.5,z, r,v+0.5,w, 0.027,0.027,4,cabin)
            end
        end
    end
    k:box(13.1,0.9,0, 0.08,2.76,5.7,hull)
    k:box(-14.6,1.1,0, 0.08,3.08,0.61,hull)
    k:box(0,-0.42,0, 18,1.13,7.23,keel)
end

local function wheelhouse(k)
    k:box(-5.3,5.77,0, 5,0.86,6.8,cabin)
    k:box(-5.3,6.83,0, 5.2,1.27,7,glass)
    k:box(-5.3,7.53,0, 5.65,0.22,7.5,cabin)
    k:tube(-3.9,7.6,0, -3.9,11.2,0, 0.14,0.08,7,sash)
    k:box(-3.9,9.1,0, 0.16,0.14,2.9,cabin)
    k:box(-4,11.2,0, 0.21,0.21,0.21,0x01ffe3b5)
    if k.detail > 1 then return end
    for side = -1, 1, 2 do
        for i = -2, 2 do
            k:box(-5.3 + i*1.28,6.83,side*3.5, 0.09,1.28,0.09,cabin)
            k:box(-5.3 + side*2.6,6.83,i*1.25, 0.09,1.28,0.09,cabin)
        end
        k:box(-6.3,7.78,side*3.3, 0.27,0.28,0.26,side == 1 and 0x01fe443a or 0x015ce692)
    end
    k:tube(-6.4,7.55,0, -6.4,8.35,0, 0.37,0.32,8,cabin)
    k:box(-6.4,8.43,0, 0.3,0.19,2.54,cabin)
end

return function(k)
    shell(k)
    k:box(0.5,2.55,0, 19.8,1.1,6.5,cabin)
    k:box(0.5,3.87,0, 19.74,1.58,6.46,glass)
    k:box(0.5,4.92,0, 19.8,0.56,6.5,cabin)
    k:box(0.5,5.26,0, 21.3,0.21,7.76,hull)
    k:box(5.5,6.57,0, 2.8,2.68,3.4,amber)
    k:box(5.5,7.81,0, 2.81,0.41,3.42,rail)
    wheelhouse(k)
    if k.detail > 1 then return end
    for side = -1, 1, 2 do
        local z = side*3.24
        for i = -7, 8 do
            k:box(i*1.26,3.85,z, 0.18,1.76,0.17,cabin)
        end
        k:box(0.5,2.5,z, 19.8,0.25,0.09,amber)
        k:box(0.5,5.22,side*3.88, 21.3,0.06,0.05,0x01ffdda1)
        k:tube(5.85,7.83,side*0.94, 6,8.39,side*0.94, 0.39,0.39,8,rail)
        k:box(side*0.62,3.28,3.28, 1.22,2.54,0.19,sash)
        k:box(side*0.62,3.69,3.39, 0.84,1.25,0.06,glass)
        if k.detail == 0 then k:lifeRing(side*2.5,3.22,3.47) end
    end
end
