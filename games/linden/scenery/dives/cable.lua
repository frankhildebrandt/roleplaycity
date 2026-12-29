local Material = require("games.linden.scenery.materials")
local Frame = require("games.linden.scenery.coast.frame")
local Bed = require("games.linden.scenery.dives.bed")
local Cable = {}
local iron, rubber, rust = Material.iron+0x54676b, 0x18272c, Material.iron+0xb65727
local copper, yellow, porcelain = 0xff9a47, 0xf3b332, 0xd4e7cd
local sin,cos,pi = math.sin,math.cos,math.pi

Cable.solids = {
    {-2.6,-4.88, 2.92,2.77,3.52}, {3.85,-5.7, 2.02,2.28,2.47},
    {1.28,-4.19, 1.65,1.58,1.42}, {-4.29,-1.23,1.68,1.48,1.1},
}

-- Turn the axis of each heavy wooden reel towards the shore. Slots between spokes expose the windings.
local function drum(k,x,z,r,yaw)
    local site = {x=k.x+x*k.c+z*k.s, y=k.y+r, z=k.z+z*k.c-x*k.s, yaw=k.yaw+yaw}
    local f = Frame.new(k.g,{x=0,z=0},site,k.detail)
    local half = r*0.52
    f:tube(0,0,-half, 0,0,half, r*0.62,r*0.62,16, rubber)
    for i=-4,4,k.detail == 0 and 1 or 3 do
        local v = i*r*0.105
        f:tube(0,0,v-r*0.045, 0,0,v+r*0.045, r*0.66,r*0.66,12, i==2 and rust or 0x273b3e)
    end
    for side=-1,1,2 do
        local v = half*side
        f:tube(0,0,v*0.88, 0,0,v*1.14, r*0.31,r*0.31,12, rust)
        f:tube(0,0,v, 0,0,v*1.24, r*0.17,r*0.17,10, iron)
        local steps = k.detail == 0 and 16 or 8
        for i=0,steps-1 do
            local a,b = i*2*pi/steps, (i+1)*2*pi/steps
            local u,w = r*cos(a),r*sin(a)
            f:tube(u,w,v, r*cos(b),r*sin(b),v, r*0.076,r*0.076,6, i%4==0 and yellow or rust)
            if i%2 == 0 then
                f:tube(0,0,v, u,w,v, r*0.115,r*0.068,5, iron)
                if k.detail == 0 then
                    f:tube(u*0.88,w*0.88,v, u*0.88,w*0.88,v+side*0.15, 0.051,0.051,6, porcelain)
                end
            end
        end
    end
end

local function lead(k,path)
    for i=2,#path do
        local a,b = path[i-1],path[i]
        k:tube(a[1],a[2],a[3], b[1],b[2],b[3], 0.121,0.121,8, rubber)
        if i%3==0 then
            local x,y,z = a[1],a[2],a[3]
            k:tube(x,y,z, x+0.12*(b[1]-x),y+0.12*(b[2]-y),z+0.12*(b[3]-z), 0.134,0.134,8, yellow)
        end
    end
end

-- The armoured sheath has split open between the porcelain terminals and the first drum.
local function cut(k)
    lead(k,{{-3.23,2.1,-4.84},{-3.98,1.24,-3.81},{-4.1,0.17,-2.62},{-3.17,0.16,-1.43},
        {-1.81,0.23,-1.66},{-1.42,0.79,-2.23},{-1.15,1.03,-2.42},{-0.7,1.06,-2.53}})
    lead(k,{{1.11,1.24,-3.56},{0.62,0.95,-3.14},{0.40,0.66,-2.84},{0.31,0.44,-2.62}})
    for side=-1,1,2 do
        for i=1,7 do
            local a = i*2*pi/7
            local x,y,z = side<0 and -0.74 or 0.33, side<0 and 1.05 or 0.46, -2.56
            k:tube(x,y,z, x-side*(0.39+0.14*cos(3*a)),y+0.24*cos(a),z+0.27*sin(a), 0.025,0.019,5, copper)
        end
    end
end

function Cable.draw(k)
    drum(k,-2.6,-4.88,1.67,0.66)
    drum(k,3.85,-5.7,1.13,-0.75)
    k:box(1.28,0.26,-4.19, 1.97,0.61,1.82, Material.concrete+0x747c78)
    k:box(1.28,0.98,-4.19, 1.6,0.89,1.36, rust)
    k:box(1.28,1.44,-4.19, 1.75,0.13,1.56, iron)
    k:box(1.28,0.91,-3.49, 1.17,0.45,0.09, rubber)
    for i=-1,1 do
        local x = 1.28+0.49*i
        k:tube(x,1.46,-4.28, x,2.28,-4.28, 0.077,0.079,8, copper)
        for j=1,5 do
            local y = 1.44+j*0.13
            k:tube(x,y,-4.28, x,y+0.075,-4.28, 0.181,0.106,9, porcelain)
        end
        k:tube(x-0.068,0.77,-3.42, x+0.085,1.03,-3.42, 0.061,0.061,4, yellow)
    end
    cut(k)
    lead(k,{{4.46,1.64,-5.7},{5.3,1.11,-4.5},{5.7,0.13,-3.2},{4.8,0.13,-2.17},
        {2.86,0.13,-2.17},{2.39,0.51,-3.61},{2.08,0.88,-4.27}})
    if k.detail > 0 then return end
    for i=1,13 do
        local x,z = (-1)^i*(4.15+1.29*sin(i*3.9)),2.39-i*0.64
        Bed.rock(k,x,z,1.51,0.8,1.3,i)
        Bed.kelp(k,x+0.55,-0.07,z+0.25,1.63+0.83*sin(i*33),i)
    end
end

return Cable
