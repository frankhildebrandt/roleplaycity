local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local iron, oxide = M.iron+0x323837, M.iron+0x753d30
local brick, zinc = M.exterior(M.brick)+0x754334, M.iron+0x7d8079
local pane = M.glass+0x36464c
local fold = {
    {-0.039,0}, {-0.024,0.82,M.iron+0x525751}, {-0.011,1,zinc},
    {0.011,1,zinc}, {0.024,0.82,zinc}, {0.039,0,M.iron+0x6a6d66},
}

local function chimney(k,x,z,y,h)
    local sides = k.detail == 0 and 32 or k.detail == 1 and 16 or 9
    k:post(x,y,z,1.96,h,brick,1.24,sides)
    k:post(x,y+h-5,z,1.54,2.4,0x9b9480,1.49,sides)
    k:post(x,y+h-0.8,z,1.45,0.96,iron,1.52,sides)
    k:post(x,y+h+0.12,z,1.24,0.06,0x1e1e1e,1.24,sides)
    k:box(x,y+h+0.37,z,0.31,0.46,0.31,0x18ff4923)
    if k.detail > 1 then return end
    for i = 1,4 do
        local r = 2.06-i*0.14
        k:post(x,y+h*i/5,z,r,0.23,iron,r,sides)
    end
    k:post(x+2.01,y,z,0.131,h-1,zinc)
end

-- Press each rib out of the shutter face. The two shoulders bend back into the sheet.
local function rib(k,y,x,u,p,q)
    local a,b,c = y+fold[1][1],0.12,0.12
    for i=2,#fold do
        local dy,r,color = unpack(fold[i])
        local v,d,e = y+dy,0.12+p*r,0.12+q*r
        k:tri(x,a,b, u,a,c, u,v,e, color)
        k:tri(x,a,b, u,v,e, x,v,d, color)
        a,b,c = v,d,e
    end
end

-- The apron is only 2.5 m deep. Wheel marks end short of the sill and the jambs lose paint at bumper height.
local function loading(k,seed)
    local drift = seed%9-4
    for i=1,16 do
        local y = i*0.36
        if i==2+seed%3 then
            local x = (seed%2==0 and 1 or -1)*(1.32+drift*0.096)
            rib(k,y,-3.59,x-0.42,0.08,0.08)
            rib(k,y,x-0.42,x,0.08,0.043)
            rib(k,y,x,x+0.63,0.043,0.08)
            rib(k,y,x+0.63,3.59,0.08,0.08)
        else
            rib(k,y,-3.59,3.59,0.08,0.08)
        end
    end
    for s=-1,1,2 do
        local n = (seed+s)%5
        local x,y = s*3.71,0.78+n*0.12
        k:bevel(x,3.07,0.21,0.27,6.096,0.42,M.iron+0x9e672c,0.02,0.014)
        k:tri(x-0.108,y+0.058,0.425,x-0.024,y-0.31-n*0.058,0.425,x+0.096,y,0.425,oxide)
        Paint.face(k,x,y,0.43,0.215,0.051,zinc,-9*s)
        Paint.face(k,x+s*0.061,y-0.105,0.43,0.083,0.046,iron,14*s)
        if n ~= 0 then
            Paint.face(k,1.5*s,0.54+n%3*0.36,0.126,0.73+n*0.33,0.058,M.iron+0x83624a,3*s)
        end
        if seed%3 == 0 then
            Paint.sheet(k,0.42*s,0.028,0.91,0.086,1.19+n*0.063,M.concrete+0x8c8173,drift)
        else
            Paint.sheet(k,s*1.04,0.028,1.38,0.26,1.53+n*0.115,M.asphalt+0x46423c,drift+s)
            Paint.sheet(k,s*0.84,0.028,1.43,0.081,1.33+n*0.147,M.asphalt+0x514b44,drift+s)
        end
    end
end

-- A ragged tide line climbs the brickwork next to the steel upright.
local function bloom(k,x,z,seed)
    local h = 0.42+seed%5*0.085
    local lime = M.salt+0x8a6250
    k:tri(x,0.022,z,x+2.31,0.022,z,x+0.92,h*0.42,z,lime)
    k:tri(x,0.022,z,x+0.92,h*0.42,z,x+0.31,h*0.63,z,lime)
    k:tri(x,0.022,z,x+0.31,h*0.63,z,x,h,z,lime)
    Paint.face(k,x+0.24,0.21,z+0.005,0.33,0.069,M.salt+0xab8b71,-6)
end

local function wall(k,w,d,h,seed)
    local bays = math.max(2,math.floor(w/5.4))
    local span = w/bays
    local z = d/2
    for i = 1,bays do
        local x = -w/2+span*(i-0.5)
        k:box(x,h-3.54,z,span-0.42,3.8,0.19,pane)
        if k.detail < 2 then
            k:box(x-span/2,h/2,z,0.41,h-0.04,0.57,oxide)
            k:box(x,h-3.41,z+0.12,span,0.098,0.08,iron)
            for s = -1,1 do k:box(x+s*span/4,h-3.54,z+0.12,0.087,3.8,0.08,iron) end
            if h > 16 then k:box(x,h-9.85,z,span-0.53,3.31,0.17,pane) end
            if k.detail == 0 and math.abs(x)>7 and (seed+i)%3 == 0 then
                bloom(k,x-span/2+0.205,z+0.006,seed+i)
            end
        end
    end
    k:box(0,3.02,z,7.23,6,0.24,iron)
    k:box(0,6.26,z+0.63,8.48,0.29,1.68,oxide)
    if k.detail == 0 then
        loading(k:at(0,0,z),seed)
        k:box(0,6.1,z+0.92,2.11,0.12,0.24,0x18ffce8b)
    end
end

-- A bank of rooftop monitors lights the fitting shops below the chimney stacks.
return function(k,p)
    local w,d,h = p.w-5,p.d-5,p.h
    k:box(0,h/2,0,w,h,d,brick)
    k:box(0,h,0,w+0.58,0.59,d+0.58,iron)
    for i = 1,math.floor(d/7) do
        local z = i*7-d/2-3.5
        k:box(0,h+1.27,z,w-4,2.32,3.91,pane)
        k:box(0,h+2.57,z,w-3.39,0.36,4.27,zinc)
    end
    if h >= 22 then
        chimney(k,w/2-3,-d/2+4,h,31)
        chimney(k,w/2-3,-d/2+10,h,26)
    end
    if k.detail == 3 then return end
    for turn = 0,3 do
        local side = turn%2 == 1
        wall(k:at(0,0,0,90*turn),side and d or w,side and w or d,h,p.x+p.z*3+turn*7)
    end
end
