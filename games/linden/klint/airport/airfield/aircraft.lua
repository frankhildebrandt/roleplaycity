local M = require("games.linden.scenery.materials")
local paint,navy,gold = M.iron+0xc1bba8,M.iron+0x293d49,M.iron+0xb17a31
local glass,iron,rubber = M.glass+0x25383f,M.iron+0x3e4543,0x242625
local sin,cos = math.sin,math.cos

-- Longitudinal stations give the tail cone its upsweep and the cockpit a sloping windscreen.
local rings = {
    {-8.42,3.04,0.09,0.09},{-7.1,2.88,0.37,0.37},{-4.1,2.24,0.91,0.88},
    {-3.04,2.13,1.04,1.02},{3.29,2.13,1.04,1.02},{4.57,2.09,0.94,0.97},
    {5.63,1.88,0.79,0.66},{6.7,1.89,0.58,0.49},{7.44,1.91,0.24,0.19},{7.53,1.91,0.026,0.026},
}

local function shell(k)
    local n = k.detail>1 and 12 or 24
    local function point(p,a)
        return p[3]*sin(a),p[2]+p[4]*cos(a),p[1]
    end
    for i=2,#rings do
        local a,b = rings[i-1],rings[i]
        for j=1,n do
            local l,r = (j-1)*2*math.pi/n,j*2*math.pi/n
            local x,y,z = point(a,l)
            local u,v,w = point(b,l)
            local d,e,f = point(b,r)
            local p,q,t = point(a,r)
            local h = cos((l+r)/2)
            local color = h < -0.5 and navy or h< -0.2 and gold or paint
            if (i==6 or i==7) and h>0.09 and h<0.92 then color = glass end
            k:tri(x,y,z,u,v,w,d,e,f,color)
            k:tri(x,y,z,d,e,f,p,q,t,color)
        end
    end
    if k.detail>1 then return end
    for s=-1,1,2 do
        for i=-3,3 do
            local z = i*0.83+0.12
            k:oval(s*0.99,2.42,z,0.099,0.287,0.241,8,iron)
            k:oval(s*1.013,2.42,z,0.092,0.246,0.201,8,glass)
        end
        k:rod(s*0.67,2.28,5.61,s*0.74,2.78,4.54,0.046,paint)
    end
    k:post(0,3.139,-1.23,0.081,0.099,0x18e03e2a)
    k:rod(0,3.12,1.68,0,3.52,1.61,0.036,iron)
end

local function wheel(k,x,z,y,r)
    k:rod(x,r,z,x,y,z,0.084,iron)
    k:rod(x-0.134,r,z,x+0.134,r,z,r,rubber,12)
    if k.detail>1 then return end
    k:rod(x-0.142,r,z,x+0.142,r,z,r*0.52,0x908e82,8)
    for s=-1,1,2 do k:box(x,0.105,z+s*r,0.42,0.145,0.16,gold) end
end

local function engine(k,x)
    k:tube(x,1.94,-1.71,x,2.03,-0.43,0.23,0.53,12,navy)
    k:rod(x,2.03,-0.43,x,2.03,2.37,0.54,paint,12)
    k:rod(x,2.03,2.37,x,2.03,2.6,0.55,iron,12)
    k:tube(x,2.03,2.6,x,2.03,3.04,0.297,0.026,10,navy)
    for i=1,4 do
        local a = i*math.pi/2+x
        local u,v = sin(a),cos(a)
        k:rod(x+0.18*u,2.03+0.18*v,2.69,x+1.49*u,2.03+1.49*v,2.69,0.108,rubber)
        k:rod(x+1.48*u,2.03+1.48*v,2.69,x+1.64*u,2.03+1.64*v,2.69,0.096,gold)
    end
    wheel(k,x,-0.49,1.63,0.369)
end

-- Sweep the chord towards the tips and raise the outer panels above the propeller nacelles.
local function wing(k,s,rise,span,z,y,root,tip)
    local x = span*s
    local a,b = z+root/2,z-root/2
    local u,v = z-0.83+tip/2,z-0.83-tip/2
    for t=-1,1,2 do
        local h,j = y+t*0.17,y+rise+t*0.064
        if t==s then
            k:tri(0,h,a,x,j,u,x,j,v,paint)
            k:tri(0,h,a,x,j,v,0,h,b,paint)
        else
            k:tri(0,h,a,x,j,v,x,j,u,paint)
            k:tri(0,h,a,0,h,b,x,j,v,paint)
        end
    end
    k:rod(0,y,a,x,y+rise,u,0.123,navy)
    k:rod(0,y,b,x,y+rise,v,0.071,iron)
    k:rod(x,y+rise,u,x,y+rise,v,0.082,navy)
end

local function plane(k)
    shell(k)
    for s=-1,1,2 do
        wing(k,s,0.74,10.43,0.36,1.51,3.04,1.18)
        wing(k,s,0.13,3.95,-7.28,5.83,1.8,0.83)
        local x = s*0.115
        k:tri(x,2.87,-7.91,x,2.87,-5.24,x,5.88,-6.76,navy)
        k:tri(x,2.87,-7.91,x,5.88,-6.76,x,5.88,-7.94,navy)
        k:tri(x,2.87,-7.91,x,5.88,-7.94,x,5.88,-6.76,navy)
        k:tri(x,2.87,-7.91,x,5.88,-6.76,x,2.87,-5.24,navy)
        k:rod(x,4.11,-7.84,x,4.94,-6.35,0.11,gold)
        k:post(s*10.41,2.3,-0.47,0.083,0.08,s>0 and 0x18ea4137 or 0x1838d485)
        engine(k,s*3.48)
    end
    k:rod(0,2.98,-7.9,0,5.87,-7.95,0.118,iron)
    k:rod(0,2.82,-5.24,0,5.89,-6.76,0.125,navy)
    wheel(k,0,4.77,1.66,0.294)
end

return function(site)
    local x,z,angle = 103,13140,-117
    local yaw = math.rad(angle)
    site.part(plane,x,z,angle)
    local function solid(u,v,w,d,h,y)
        site.solid(x+u*cos(yaw)+v*sin(yaw),z+v*cos(yaw)-u*sin(yaw),w,d,h,y,angle)
    end
    solid(0,-0.35,2.08,15.77,2.37,0.85)
    solid(0,-0.14,20.87,2.29,1.12,1.31)
    solid(0,-7.35,0.39,1.84,3.13,2.86)
    solid(0,-7.76,7.86,1.56,0.44,5.61)
    solid(0,4.77,0.39,0.63,1.58,0)
    for s=-1,1,2 do
        solid(s*3.48,0.58,1.08,4.65,1.12,1.43)
        solid(s*3.48,-0.49,0.42,0.74,1.48,0)
        solid(s*3.48,2.69,3.04,0.34,3.05,0.49)
    end
end
