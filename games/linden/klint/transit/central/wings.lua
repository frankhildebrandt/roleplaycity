local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Weather = require("games.linden.klint.civic.weather")
local top = require("games.linden.klint.rooftops")
local iron, zinc = M.iron+0x303636, M.iron+0x797970
local stone, sill = M.exterior(M.concrete)+0x70695e, M.concrete+0x998e7a
local pane, room = M.glass+0x364448, M.lit+0x64584a
local slate, green = M.roof+0x444541, M.iron+0x31524d
-- The middle house wears steel panels that were enamelled once. Rust follows their joints.
local enamel,rust = M.iron+0x8b968a,M.iron+0x7b4b30
local walls = {M.salt+0x674137,enamel,stone}

local function tank(k)
    local sides = k.detail == 0 and 24 or 12
    for s = -1,1,2 do
        for t = -1,1,2 do k:box(1.43*s,1.18,1.43*t,0.22,2.38,0.22,iron) end
        k:rod(-1.43*s,0,1.43*s,1.43*s,2.27,1.43*s,0.095,iron)
    end
    k:box(0,2.27,0,4.52,0.22,4.52,iron)
    k:post(0,2.38,0,2.13,4.5,M.planks+0x664c39,nil,sides)
    k:post(0,6.86,0,2.42,1.12,zinc,0.16,sides)
    if k.detail < 2 then
        for i = 0,4 do k:post(0,2.59+i,0,2.17,0.081,iron,nil,sides) end
        k:post(0,0,2.28,0.114,6.61,iron)
    end
end

local function escape(k,n)
    for i = 1,n do
        local y = 4.53+(i-1)*3.2
        k:box(0,y,0.59,4.44,0.14,1.22,iron)
        k:box(0,y+1.05,1.16,4.42,0.073,0.075,iron)
        for s = -1,1,2 do
            k:box(2.15*s,y+0.55,1.16,0.074,1.092,0.075,iron)
            k:box(2.15*s,y+1.05,0.58,0.074,0.079,1.18,iron)
            if i < n then k:rod(-1.83,y+0.04,0.6+s*0.36,1.83,y+3.18,0.6+s*0.36,0.088,iron) end
        end
        if k.detail == 0 then
            for j = -5,5 do k:box(j*0.36,y+0.56,1.16,0.03,1.05,0.031,iron) end
            if i < n then
                for j = 1,11 do k:box(-1.83+j*0.305,y+j*0.267,0.6,0.32,0.065,0.74,iron) end
            end
        end
    end
end

-- Steel frames divide the shop glass between two stone piers.
local function shopfront(k,w,step,count)
    k:box(0,1.84,0,w-0.8,2.88,0.11,pane)
    for i = 1,count do
        local x = (i-(count+1)/2)*step
        for s = -1,1 do Paint.face(k,x+s*(step-0.44)/2,1.84,0.072,s==0 and 0.07 or 0.12,2.88,iron) end
    end
    for i = 0,count do
        k:box((i-count/2)*step,1.9,0.085,0.32,3.76,0.35,stone)
    end
    k:box(0,2.52,0.09,w-1.45,0.12,0.12,iron)
    k:box(0,0.44,0.07,w-0.28,0.72,0.22,stone)
end

local function panels(k,w,n,step,count)
    for i=0,count do Paint.face(k,(i-count/2)*step,4.2+1.6*n,0.012,0.07,3.2*n-0.3,iron) end
    for i=1,n do
        local y = 4.34+i*3.2-0.45
        Paint.face(k,0,y,0.014,w,0.05,iron)
        Weather.runs(k,0,y-0.02,0.018,w-0.3,count*2,1.5,i*3+math.floor(w),rust,enamel)
    end
end

local function facade(k,w,n,seed)
    local count = math.floor(w/2.63)
    local step = (w-1.42)/count
    if seed==2 and k.detail<2 then panels(k,w,n,step,count) end
    for i = 1,n do
        local y = 5.94+(i-1)*3.2
        for j = 1,count do
            local x = (j-(count+1)/2)*step
            local color = (i*3+j*5+seed)%11 < 2 and room or pane
            Paint.face(k,x,y,0.039,1.53,2.13,iron)
            Paint.face(k,x,y,0.064,1.31,1.86,color)
            if k.detail < 2 then k:box(x,y-1.08,0.09,1.79,0.128,0.26,sill)
            else Paint.face(k,x,y-1.08,0.1,1.79,0.128,sill) end
            if k.detail<2 then Paint.face(k,x,y+0.14,0.076,1.42,0.096,iron) end
            if seed == 2 then Paint.face(k,x,y,0.078,0.069,1.94,iron) end
        end
    end
    shopfront(k,w,step,count)
    k:box(0,3.54,0.26,w,0.43,0.74,green)
end

local function kiosk(k)
    k:box(0,3.39,0.82,8.76,0.26,1.91,iron)
    k:box(0,3.38,1.74,8.8,0.18,0.14,M.iron+0xa16e31)
    k:box(0,1.47,0.27,8.38,2.08,0.33,M.glass+0x475550)
    for i = -1,1 do
        local x = i*2.7
        k:box(x,3.24,0.97,1.83,0.06,0.23,0x18ffe7ba)
        k:box(x,1.11,0.53,2.54,0.1,0.93,zinc)
        k:box(x,1.17,0.59,0.58,0.056,0.32,iron)
        k:box(x,1.77,0.49,0.44,0.032,0.094,zinc)
        k:box(x,0.58,0.34,2.54,1.03,0.44,green)
        for s = -1,1,2 do
            k:box(x+s*1.23,1.72,0.48,0.13,2.72,0.17,iron)
            k:box(x+s*1.08,1.6,0.48,0.064,1.37,0.09,zinc)
        end
    end
end

local function building(k,d,n,style)
    local h = 4.34+3.2*n
    k:box(0,h/2,0,10,h,d,walls[style])
    k:box(0,h,0,10.64,0.59,d+0.65,slate)
    k:box(0,4.03,0,10.53,0.32,d+0.52,sill)
    if style == 1 then tank(k:at(0,h+0.29,1.65)) end
    top(k,{x=0,z=0,w=10.1,d=d+0.1},h+0.295,"oldtown",style*7+d*3,{wall=walls[style],trim=sill},
        {{x=0,z=-d/3,w=5.6,d=4.6},style == 1 and {x=0,z=1.65,w=5,d=5} or nil})
    if k.detail == 3 then return end
    for s = -1,1,2 do
        facade(k:at(0,0,d*s/2,s==1 and 0 or 180),10,n,style)
        facade(k:at(5*s,0,0,s*90),d,n,style)
    end
    k:box(0,h+1.24,-d/3,4.86,2.04,3.92,stone)
    k:box(0,h+2.28,-d/3,5.04,0.21,4.09,slate)
    if style < 3 then escape(k:at(-5,0,0,-90),n) end
    if d == 24 then kiosk(k:at(5,0,0,90)) end
end

local function pavement(k)
    k:box(0,0.005,0,14,0.18,76,M.flags+0x736e65)
    if k.detail > 1 then return end
    for i = -12,12 do Paint.sheet(k,0,0.098,3*i,14,0.023,0x4e4e48) end
end

return function(site)
    for s = -1,1,2 do
        local x = 264+s*31
        local yaw = s==1 and 180 or 0
        site.part(pavement,x,12024,0)
        for i = -1,1 do
            local z = 12024+i*28
            local d = i==0 and 24 or 15
            local n = i==0 and 7-s or 4+s*i
            site.part(building,x,z,yaw,d,n,2+s*i)
            site.solid(x,z,10.22,d+0.22,4.34+n*3.2)
        end
        site.solid(x-s*5.49,12024,0.98,8.12,1.17)
        site.light(x-s*6.2,2.96,12024,7.23,0xffd49f,1.3)
    end
end
