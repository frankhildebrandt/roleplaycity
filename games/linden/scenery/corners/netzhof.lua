local Props = require("games.linden.scenery.corners.props")
local Hoist = require("games.linden.scenery.corners.hoist")
local iron, ochre, rust = 0x344246, 0xcb913e, 0x984f35
local Yard = {
    wood = 0x9b7751, base = iron,
    winch = Hoist.winch, jib = Hoist.jib,
    sign = {text = "NETZHOF 7", x = -0.5, y = 3.13, z = 0.26, w = 3.7, paint = 0x214949, ink = 0xf3ddad},
    lamp = {x = 0.38, y = 2.58, z = -1.32, radius = 6.4, power = 1.12, color = 0xffb76b},
}

-- A heavy wet net sags between the two hooks. One cork is missing from the float line.
local function net(k)
    local function knot(i, row)
        local t = i/10
        local sag = math.sin(math.pi*t)
        return -3.44 + 4.17*t + row*0.062, 2.73 - sag*0.35 - row*0.254, -3.58 + sag*0.12
    end
    for i = 0, 10 do
        local x, y, z = knot(i, 0)
        if i == 0 or i == 10 then k:box(x,y,z-0.12, 0.086,0.12,0.275,iron) end
        if i ~= 7 then k:tube(x,y-0.089,z, x,y+0.089,z, 0.075,0.069,6,i%3 == 1 and 0xd7b775 or 0xc36636) end
        for row = 0, k.detail == 0 and 5 or 0 do
            x, y, z = knot(i, row)
            if i < 10 and (i ~= 7 or row < 4) then
                local u, v, w = knot(i+1, row)
                local r = row == 0 and 0.024 or 0.011
                k:tube(x,y,z, u,v,w, r,r,3,0x897957)
            end
            if row > 0 then
                local u, v, w = knot(i, row-1)
                k:tube(x,y,z, u,v,w, 0.012,0.012,3,0x504f3c)
            end
        end
    end
end

function Yard.yard(k)
    if k.detail == 2 then return end
    for i = -2, 2 do
        k:box(i*2.8,-0.04,0, 2.778,0.126,9.52, i%2 == 0 and 0x14838780 or 0x147f817a)
    end
    local l = Yard.lamp
    k:tube(l.x,l.y+0.1,l.z, l.x,3.21,l.z, 0.026,0.026,5,iron)
    k:tube(l.x,l.y+0.08,l.z, l.x,l.y+0.27,l.z, 0.32,0.078,9,ochre)
    k:tube(l.x,l.y-0.07,l.z, l.x,l.y+0.1,l.z, 0.084,0.114,7,0x18ffdb92)
    net(k)
    if k.detail > 0 then return end
    Props.spill(k,2.7,1.97,1.16,0.87,0x14575b53)
    Props.spill(k,1.98,2.89,0.28,0.17,0x1461665b)
    Props.spill(k,-0.35,-2.36,0.99,0.83,0x1467655a)
    for i = -2, 2 do
        k:box(-2.39,0.034,1.3+i*1.25, 0.102,0.012,0.91,0xbd9e59)
    end
    for i = 1, 5 do
        k:box(4.66,0.034,3.44-i*0.16, 1.36,0.013,0.092,0x4b514c)
    end
end

function Yard.container(k, p)
    k:box(0,1.28,0, p.w-0.09,2.64,p.d-0.15,0x8c4a34)
    if k.detail == 2 then return end
    for side = -1, 1, 2 do
        k:box(side*0.58,1.3,2.989, 1.118,2.35,0.07,0xa3593c)
        for endZ = -1, 1, 2 do
            k:box(side*1.165,1.27,endZ*2.977, 0.13,2.64,0.14,iron)
            k:box(0,1.29+side*1.24,endZ*2.964, 2.18,0.12,0.134,iron)
        end
        if k.detail == 0 then
            for i = -9, 9 do k:box(side*1.194,1.3,i*0.302, 0.06,2.43,0.084,rust) end
            for _, x in ipairs({0.24, 0.94}) do
                k:box(side*x,1.3,3.04, 0.042,2.32,0.048,0xafa896)
                k:box(side*x,0.84,3.068, 0.28,0.056,0.045,iron)
            end
        end
    end
    Props.stains(k,0,2.454,3.032,2,10,0x7d432f)
    k:box(-0.61,1.71,3.039, 0.392,0.47,0.043,0xbf9958,math.pi/4)
    for i = -1, 1 do k:box(0.58,2.06+i*0.087,3.031, 0.375-i*0.056,0.04,0.033,0xdbc38e) end
end

function Yard.screen(k, p)
    k:box(0,1.54,0, p.w,3.32,0.13,0x366062)
    if k.detail == 2 then return end
    k:box(0,0.18,0, p.w+0.02,0.55,0.28,0x5c5142)
    k:box(0,3.09,0, p.w+0.04,0.2,0.24,iron)
    if k.detail > 0 then return end
    for i = -18, 18 do
        k:box(i*0.282,1.72,0, 0.065,2.6,0.196,i%8 == 3 and 0x655445 or 0x446e6d)
    end
    Props.stains(k,0,3,0.108,p.w,17,0x664335)
end

function Yard.fence(k, p)
    k:box(0,1.01,0, 0.115,2.18,p.d,0x716955)
    if k.detail > 1 then return end
    for side = -1, 1, 2 do
        k:box(0,1,1.65*side, 0.245,2.32,0.17,iron)
        k:box(0,1.04+side*0.67,0, p.w,0.13,p.d-0.06,0x624938)
    end
end

function Yard.post(k, p)
    k:box(0,1.55,0, 0.176,3.3,0.176,ochre)
    if k.detail > 1 then return end
    k:box(0,0.3,0, p.w,0.75,p.d,iron)
    k:tube(0,2.44,0, 0,3.22,-0.82, 0.066,0.066,4,iron)
    Props.stains(k,0,1.47,0.097,0.035,2,rust)
end

function Yard.awning(k, p)
    k:box(0,0.091,0, p.w,0.194,p.d,0x466469)
    if k.detail > 1 then return end
    k:box(0,-0.038,1.96, p.w-0.06,0.21,0.32,ochre)
    if k.detail == 0 then
        for i = -14, 14 do k:box(i*0.246,0.185,0, 0.05,0.067,p.d-0.05,0x536e6c) end
    end
end

-- The end of the coiled mooring line hangs over the crate lip.
local function rope(k)
    local x, y, z = -0.07, 0.888, 0
    for i = 1, 27 do
        local a, r = i*math.pi/6, 0.181 + i*0.0061
        local u, v = -0.25 + r*math.cos(a), r*math.sin(a)
        k:tube(x,y,z, u,y,v, 0.031,0.031,5,0xc0a270)
        x, z = u, v
    end
    k:tube(x,y,z, 0.12,y,0.72, 0.031,0.031,5,0xc0a270)
    k:tube(0.12,y,0.72, 0.17,0.331,0.742, 0.031,0.036,5,0xae895b)
end

function Yard.crates(k, p)
    if k.detail > 1 then return k:box(0,p.h/2,0, p.w,p.h,p.d,0x866046) end
    for i = 0, p.h/0.87-1 do
        local y = i*0.87 + 0.44
        k:box(0,y,0, p.w-0.09,0.84,p.d-0.08,0x896448)
        for side = -1, 1, 2 do
            k:box(0,y+side*0.31,0, p.w-0.02,0.13,p.d,0xaf8556)
            k:box(side*0.86,y,0, 0.064,0.858,p.d+0.036,iron)
            if k.detail == 0 then k:box(0,y,side*0.654, 0.41,0.2,0.04,0xcebb8b) end
        end
    end
    if k.detail == 0 and p.h < 1 then rope(k) end
end

function Yard.drum(k, p)
    k:tube(0,-0.04,0, 0,p.h,0, 0.36,0.36,9,0x5b736f)
    if k.detail > 0 then return end
    for i = 0, 3 do k:tube(0,0.05+i*0.28,0, 0,0.095+i*0.28,0, 0.38,0.38,9,0x674838) end
    Props.cup(k,0.13,p.h,0.08,0xdac6a0)
    Props.cup(k,-0.16,p.h,-0.04,0x31535a)
end

return Yard
