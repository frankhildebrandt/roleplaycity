local Props = require("games.linden.scenery.corners.props")
local Terrain = require("games.linden.island.terrain")
local Plants = require("games.linden.scenery.nature.plants")
local brick, soot, moss, oxide = 0x984f3a, 0x453e35, 0x656c45, 0x813e2d
local Works = {
    wood = 0x846644, base = 0x77705e,
    sign = {text = "SCHÖPFWERK II", x = -0.35, y = 2.47, z = -3.58, w = 4.7, paint = 0x455448, ink = 0xe9d4a9},
    lamp = {x = -3.11, y = 2.33, z = -3.18, radius = 6.35, power = 1.18, color = 0xffc073},
}

-- Each surviving slab follows the two original terrain triangles, including their diagonal.
local function slab(k, height, x, z, color)
    local a, b, c, d = x+0.016, z+0.016, x+1.984, z+1.984
    k:tri(a,height(a,b),b, a,height(a,d),d, c,height(c,b),b, color)
    k:tri(c,height(c,b),b, a,height(a,d),d, c,height(c,d),d, color)
end

-- The old high-water marks survive below the pump house sign.
local function gauge(k)
    k:box(0.57,1.08,-3.585, 0.265,1.89,0.12,soot)
    k:box(0.57,1.08,-3.513, 0.207,1.825,0.043,0xd1c4a4)
    if k.detail > 0 then return end
    for i = 1, 17 do
        local side = i%2 == 0 and 1 or -1
        k:box(0.57+side*0.047,0.17+i*0.101,-3.485, 0.111,0.066,0.024,i > 11 and oxide or soot)
    end
    k:box(0.57,1.431,-3.463, 0.32,0.04,0.042,oxide)
end

function Works.yard(k, site)
    if k.detail > 1 then return end
    local sample = Terrain.sampler()
    local function height(x, z) return sample(site.x+x, site.z+z) - site.y + 0.022 end
    for x = -4, 4, 2 do
        slab(k,height,x,-4,0x14847e68)
        if x ~= 2 then slab(k,height,x,-2,0x14948c73) end
    end
    slab(k,height,-4,0,0x147f7a61)
    gauge(k)
    local l = Works.lamp
    k:box(l.x,l.y+0.26,-3.39, 0.084,0.085,0.53,soot)
    k:tube(l.x,l.y+0.13,l.z, l.x,l.y+0.27,l.z, 0.24,0.063,8,moss)
    k:tube(l.x,l.y-0.11,l.z, l.x,l.y+0.14,l.z, 0.09,0.12,8,0x18ffca70)
    if k.detail > 0 then return end
    for i, t in ipairs({{-3.8,2.4}, {-3.6,2}, {-4.7,3.8}, {1.8,-1.03}, {3.56,1.8}, {5.21,0.6}, {4.99,2.6},
                       {-3.76,-1.5}, {-3.57,-1.05}, {-3.82,-0.74}, {-3.44,-3.2}, {1.38,-3.27}}) do
        local x, z = unpack(t)
        Plants.patch(k.g, k.b.x+x, site.y+height(x,z)-0.02, k.b.z+z, "grass", i*0.131%1)
    end
end

function Works.chimney(k, p)
    k:box(0,0.83,0, p.w,1.9,p.d,brick)
    local n = k.detail == 2 and 6 or 12
    k:tube(0,1.74,0, 0,p.h-0.24,0, 0.89,0.55,n,brick)
    k:tube(0,p.h-0.27,0, 0,p.h,0, 0.67,0.65,n,soot)
    if k.detail > 1 then return end
    k:box(0,1.75,0, 2.09,0.18,2.09,0x746451)
    k:box(0,0.69,0.992, 0.94,1.25,0.09,soot)
    for i = 0, 4 do
        local y, r = 2.1 + i*1.41, 0.9 - i*0.073
        k:tube(0,y,0, 0,y+0.091,0, r,r,n,0x524439)
    end
    if k.detail > 0 then return end
    for i = -2, 2 do k:box(i*0.165,0.68,1.063, 0.055,1.17,0.075,0x665a48) end
    Props.stains(k,0,1.66,0.996,1.8,11,0x6a4835)
end

function Works.brick(k, p)
    k:box(0,1.51,0, p.w,3.26,p.d,0xa68c71)
    if k.detail > 1 then return end
    k:box(0,0.19,0, p.w+0.04,0.58,p.d+0.046,moss)
    k:box(0,0.57,0, p.w-0.06,0.08,p.d+0.04,0x756955)
    if k.detail > 0 then return end
    for i = 0, 17 do
        local x = -3.87 + i*0.455
        k:box(x,3.15,0, 0.442,0.13+0.077*(i%3),0.456,i%3 == 2 and 0x794635 or brick)
        for j = 1, (i*3%7) do
            k:box(x+0.098*(j%2),3.18-j*0.164,0.237, 0.438,0.146,0.056, j%3 == 0 and 0x995a42 or brick)
        end
    end
    Props.stains(k,-0.78,2.17,0.255,4.52,13,0x82755b)
    Props.stains(k,0,0.56,0.269,p.w-0.24,21,0x666346)
    k:tri(-3.45,3.1,0.278, -3.19,2.02,0.278, -3.34,2.98,0.278, 0x614d43)
    k:tri(-3.21,2.12,0.26, -3.58,1.66,0.26, -3.15,2.16,0.26, 0x614d43)
    k:tri(-3.57,1.7,0.26, -3.29,1.11,0.26, -3.53,1.73,0.26, 0x614d43)
end

function Works.ruin(k, p)
    k:box(0,p.h/2-0.06,0, p.w,p.h+0.12,p.d,brick)
    if k.detail > 1 then return end
    k:box(0,0.16,0, p.w+0.044,0.54,p.d-0.014,moss)
    for i = 1, math.floor(p.d/0.4) do
        if i ~= 3 then k:box(0,p.h,0.402*i-p.d/2-0.18, 0.49,0.13+i%2*0.13,0.387,0x7d4938) end
    end
    if k.detail ~= 0 then return end
    for i = 1, math.floor(p.d*3) do
        local z = -p.d/2 + i*0.29
        local y = 0.55 + (i*11%7)*0.154
        if y < p.h then k:box(0,y,z, 0.554,0.14,0.28,i%2 == 0 and 0x834c38 or 0xab674d) end
    end
end

-- The culvert and the flywheel both need an open bore with visible inner walls.
local function rim(k, x, y, z, radius, bore, depth, color)
    local n = k.detail == 0 and 16 or 9
    for i = 1, n do
        local a, b = 2*math.pi*(i-1)/n, 2*math.pi*i/n
        for side = -1, 1, 2 do
            local f, r = z+depth*side/2, z-depth*side/2
            local u, v = side == 1 and radius or bore, side == 1 and bore or radius
            local ax, ay = x+u*math.cos(a), y+u*math.sin(a)
            local bx, by = x+u*math.cos(b), y+u*math.sin(b)
            local cx, cy = x+v*math.cos(a), y+v*math.sin(a)
            k:tri(ax,ay,r, bx,by,r, bx,by,f, color)
            k:tri(ax,ay,r, bx,by,f, ax,ay,f, color)
            k:tri(cx,cy,f, ax,ay,f, bx,by,f, color)
            k:tri(cx,cy,f, bx,by,f, x+v*math.cos(b),y+v*math.sin(b),f, color)
        end
    end
end

function Works.culvert(k, p)
    rim(k,0,0.706,0,p.w/2,0.585,p.d,0x8c8672)
    if k.detail > 0 then return end
    for side = -1, 1, 2 do k:box(side*0.59,0.03,0, 0.25,0.26,1.75,0x706045) end
end

function Works.pump(k, p)
    k:box(0,0.11,0, p.w,0.46,p.d,0x787462)
    k:box(-0.56,0.88,-0.09, 1.63,1.14,1.23,0x395653)
    k:tube(1.05,0.3,0, 1.05,1.98,0, 0.31,0.31,9,oxide)
    k:tube(1.05,1.87,-0.95, 1.05,1.87,0.16, 0.32,0.32,9,oxide)
    if k.detail == 2 then return end
    rim(k,-0.58,1.27,0.87,0.807,0.69,0.216,oxide)
    k:tube(-0.58,1.27,0.48, -0.58,1.27,1.04, 0.23,0.157,9,soot)
    for i = 1, 6 do
        local a = i*math.pi/3
        k:tube(-0.58,1.27,0.87, -0.58+0.74*math.cos(a),1.27+0.74*math.sin(a),0.87, 0.062,0.043,5,oxide)
    end
    if k.detail > 0 then return end
    for _, y in ipairs({0.52,1.34}) do k:tube(1.05,y,0, 1.05,y+0.12,0, 0.376,0.376,10,soot) end
    k:tube(1.05,1.87,0.145, 1.05,1.87,0.177, 0.244,0.244,10,soot)
    for i = 0, 8 do k:box(-1.21+i*0.16,1.433,-0.09, 0.059,0.105,1.11,0x4a6560) end
end

return Works
