local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Spills = require("games.linden.scenery.traces.models.spills")
local iron,road,side = M.iron+0x41433f, M.asphalt+0x353639, M.asphalt+0x464748
local white,yellow,red = M.chalk+0xd5d0c3, M.chalk+0xd9a436, M.chalk+0xad4932
local blue,ivory = 0x184ca5ff,0x18fff1ce
local symbols = {
    [0]={-1.6,-4,1.6,-4,1.6,4,-1.6,4,-1.6,-4},
    [9]={-1.6,4,1.6,4,1.6,-4,-1.6,-4,-1.6,-0.4,1.6,-0.4},
    [2]={-1.6,-4,1.6,-4,1.6,-0.2,-1.6,0.2,-1.6,4,1.6,4},
    [7]={-1.6,-4,1.6,-4,-1.2,4},
}

local function lamp(k,x,z,color)
    if k.detail > 1 then return end
    k:post(x,0,z,0.185,0.12,iron,0.128)
    k:post(x,0.112,z,0.108,0.18,color,0.084)
end

-- Read each runway number from the corresponding approach.
local function threshold(k,a,b)
    Paint.sheet(k,1.4,0.039,0,0.64,28,white)
    for s = -1,1,2 do
        for i = 1,4 do Paint.sheet(k,10,0.039,s*(i*2.88-0.8),13.3,1.64,white) end
        Paint.sheet(k,83,0.04,s*7.15,21,3.54,white)
        for i = 1,3 do Paint.sheet(k,54,0.043,s*(4.4+i*1.52),12,0.94,white) end
        for i = 1,6 do
            lamp(k,-0.68,s*(i*2.37-0.97),0x1841d582)
            lamp(k,-1.14,s*(i*2.37-0.97),0x18ee4929)
        end
    end
    Paint.stroke(k:at(28,0,-2.61,-90),0.041,0.91,white,symbols[a])
    Paint.stroke(k:at(28,0,2.61,-90),0.041,0.91,white,symbols[b])
end

local function runway(k,i)
    Paint.sheet(k,0,0.027,0,30,30,road)
    if k.detail == 3 then return end
    for s = -1,1,2 do
        if s>0 or (i~=2 and i~=17) then Paint.sheet(k,0,0.038,s*14.28,30,0.28,white) end
        lamp(k,0,s*15.51,ivory)
    end
    if i>1 and i<18 then Paint.sheet(k,0,0.039,0,14.4,0.44,white) end
    if k.detail > 1 then return end
    for s = -1,1,2 do
        Paint.sheet(k,0,0.03,s*5.2,30,0.053,0x28292b)
        local wear = math.min(i,19-i)
        if wear>2 and wear<=7 then
            for j = 1,5 do
                local z = s*(1.22+j*0.354)
                Paint.sheet(k,math.sin(i*j)*2,0.03+j*0.0007,z,16+(i*j)%10,0.183,0x292a2c,j*0.22)
            end
        end
    end
    if k.detail==0 and i%3==0 then Repairs.nahtverguss(k:at(-4,0.031,8,i*41)) end
end

local function taxi(k,i)
    Paint.sheet(k,0,0.024,0,44,14,side)
    local x = i==1 and 9 or i==11 and -9 or 0
    Paint.sheet(k,x,0.035,0,x==0 and 44 or 26,0.18,yellow)
    for s = -1,1,2 do
        if s>0 and i>1 and i<11 or s<0 and i<5 then
            lamp(k,0,s*7.46,blue)
            Paint.sheet(k,0,0.031,s*6.66,44,0.136,yellow)
        end
    end
end

local function bend(k,x,z,s,dir)
    local u,v=x,z-11*dir
    for i=1,10 do
        local angle = math.pi*i/20
        local a,b = x-s*11*math.sin(angle),z-dir*11*math.cos(angle)
        Paint.stroke(k,0.043,0.182,yellow,{u,v,a,b})
        u,v=a,b
    end
end

-- The two taxiway ends turn onto the same runway from opposite directions.
local function throat(k,s)
    Paint.sheet(k,0,0.024,31,14,48,side)
    Paint.sheet(k,0,0.035,35,0.18,48,yellow)
    bend(k,s*11,11,s,1)
    bend(k,s*11,59,s,-1)
    for t = -1,1,2 do
        for i=1,2 do lamp(k,t*7.4,i*20,blue) end
        Paint.sheet(k,t*6.67,0.035,31,0.125,48,yellow)
    end
    for i=1,2 do
        Paint.sheet(k,0,0.038,26+i*0.52,12.9,0.28,yellow)
        for j=-4,4 do Paint.sheet(k,j*1.41,0.038,27.2+i*0.52,0.85,0.28,yellow) end
    end
end

local function apron(k,i)
    Paint.sheet(k,0,0.021,0,38,37,M.concrete+(i%3==0 and 0x68665f or 0x716f68))
    if k.detail > 1 then return end
    for j = -3,2 do
        Paint.sheet(k,j*38/6,0.024,0,0.041,37,0x4b4a46)
        Paint.sheet(k,0,0.025,j*37/6,38,0.041,0x4b4a46)
    end
    if k.detail > 0 then return end
    Spills.oelhaut(k:at(i%8-7,0.028,3,i*17))
    if i%2==0 then Spills.reifenbogen(k:at(9,0.027,4,i*41)) end
end

local function stand(k)
    Paint.sheet(k,0,0.038,14,0.19,42,yellow)
    Paint.sheet(k,0,0.039,-7,4.07,0.24,yellow)
    for s = -1,1,2 do
        Paint.sheet(k,s*13,0.037,0,0.21,28,red)
        Paint.sheet(k,s*10,0.037,-14,6,0.21,red)
        bend(k,s*11,35,s,-1)
    end
end

local function walkway(k)
    for s=-1,1,2 do Paint.sheet(k,1.5*s,0.035,9.5,0.14,19,white) end
    for i=1,9 do Paint.sheet(k,0,0.035,i*0.72+6,2.62,0.39,white) end
end

return function(site)
    for i=1,18 do site.part(runway,-355+30*i,13255,0,i) end
    site.part(threshold,-340,13255,0,0,9)
    site.part(threshold,200,13255,180,2,7)
    for i=1,11 do site.part(taxi,-334+44*i,13185,0,i) end
    site.part(throat,-305,13185,0,1)
    site.part(throat,165,13185,0,-1)
    for i=0,7 do
        for j=0,1 do site.part(apron,-89+i*38,13122.5+37*j,0,i*2+j) end
    end
    for _,x in ipairs({-47,5,54,103,158}) do site.part(stand,x,13139,0) end
    site.part(walkway,84,13104,0)
end
