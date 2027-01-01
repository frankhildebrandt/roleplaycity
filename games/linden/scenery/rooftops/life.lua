-- Places where people spend time on a roof. The ground of each one is a clear shape from the air.
local M = require("games.linden.scenery.materials")
local Furniture = require("games.linden.scenery.rooftops.furniture")
local lounger,parasol,meal = Furniture.lounger,Furniture.parasol,Furniture.meal
local festoon,bed,floor,fabrics = Furniture.festoon,Furniture.bed,Furniture.floor,Furniture.fabrics
local Life = {}
local iron,timber,planks = M.iron+0x343b3c,M.exterior(M.planks)+0x7a5c41,M.exterior(M.planks)+0x94765a
local glow = 0x18ffd59a

local function pick(list,roll) return list[1+math.floor(roll()*#list)] end

Life.sundeck = {w=6,d=4.6,draw=function(s,_,roll)
    local cloth = pick(fabrics,roll)
    floor(s,6,4.6,planks)
    local on = s:at(0,0.12,0)
    parasol(on,-0.2,0,-0.6,pick(fabrics,roll))
    if s.detail>2 then return end
    for i=-1,1,2 do lounger(on,i*0.9-0.2,0.6,cloth) end
    meal(on,2.1,-1,cloth)
    festoon(on,5.8,4.4)
end}

Life.garden = {w=6.4,d=5,draw=function(s,_,roll)
    s:flat(0,0.03,0,6.4,5,M.pavers+0x9a8f7c)
    for side=-1,1,2 do
        bed(s,side*1.65,-1.9,2.7,0.95,roll)
        bed(s,side*1.65,0.1,2.7,0.95,roll)
    end
    if s.detail>1 then return end
    meal(s,0,1.75,pick(fabrics,roll))
    s:tube(2.7,0,1.9,2.7,0.95,1.9,0.34,0.3,10,M.iron+0x3e5a63)
end}

Life.grill = {w=3.8,d=3,draw=function(s,_,roll)
    local cloth = pick(fabrics,roll)
    s:flat(0,0.03,0,3.8,3,M.wear+0x6f6656)
    parasol(s,0.6,0,0,cloth)
    if s.detail>1 then return end
    meal(s,0.6,0.2,cloth)
    s:tube(-1.3,0.62,-0.6,-1.3,0.86,-0.6,0.18,0.32,10,iron)
    s:tube(-1.3,0.86,-0.6,-1.3,1.08,-0.6,0.32,0.06,10,iron)
    for i=-1,1 do s:tube(-1.3+i*0.2,0,-0.6+(i==0 and 0.2 or -0.1),-1.3,0.66,-0.6,0.02,0.02,4,iron) end
    s:box(-1.4,0.22,0.7,0.62,0.44,0.42,M.lacquer+0x9a3a32)
end}

-- Sheets and shirts on four lines between two steel frames.
Life.washing = {w=5.2,d=2.6,draw=function(s,_,roll)
    if s.detail>1 then return end
    for side=-1,1,2 do
        s:tube(side*2.5,0,0,side*2.5,2.1,0,0.05,0.05,5,iron)
        s:box(side*2.5,2.08,0,0.06,0.06,2.3,iron)
    end
    for line=-1,1 do
        local x,z = -2.3,line*0.9
        if s.detail==0 then s:tube(-2.5,2.08,z,2.5,2.08,z,0.012,0.012,3,0xd6d2c4) end
        while x<1.6 do
            local w,h = 0.5+roll()*1.1,0.6+roll()*0.8
            if roll()<0.72 and x+w<2.3 then s:box(x+w/2,2.05-h/2,z,w,h,0.025,pick(fabrics,roll)) end
            x = x+w+0.12
        end
    end
end}

-- A painted loft with a wire run in front. The roof around it has gone pale.
Life.loft = {w=4,d=3.4,draw=function(s,_,roll)
    local paint = pick({M.exterior(M.planks)+0x5f7a72,M.exterior(M.planks)+0x8d8468,M.exterior(M.planks)+0x7d4f43},roll)
    s:flat(0,0.02,0,4,3.4,M.concrete+0xb3b1a8)
    s:box(0,1.15,-0.7,3.4,1.7,1.6,paint)
    s:quad({-1.85,1.95,0.25},{1.85,1.95,0.25},{1.85,2.4,-1.65},{-1.85,2.4,-1.65},M.iron+0x8c918d)
    if s.detail>1 then return end
    for a=-1,1,2 do for b=0,1 do s:box(a*1.5,0.15,-0.1-b*1.2,0.14,0.3,0.14,timber) end end
    for i=-2,2 do s:box(i*0.62,1.3,0.12,0.42,0.5,0.04,iron) end
    s:box(0,0.34,0.75,3.4,0.06,1.3,timber)
    for i=-3,3 do s:box(i*0.56,1.1,1.38,0.03,1.5,0.03,iron) end
    for i=0,2 do s:box(0,0.4+i*0.72,1.38,3.4,0.03,0.03,iron) end
    if s.detail>0 then return end
    for i=1,5 do
        local x = (roll()-0.5)*3.2
        s:box(x,2.1+i%2*0.1,0.05-i*0.25,0.12,0.13,0.26,i%2==0 and 0x6f7780 or 0xd4d2cc)
    end
end}

-- A single basket with its free throw lane painted on the roof.
local white,key,ground = 0xd9d6c9,M.wear+0x9a4a38,M.wear+0x46685a
Life.court = {w=7.6,d=7.4,draw=function(s)
    s:flat(0,0.03,0,7.6,7.4,ground)
    s:flat(0,0.04,-1.4,3,4.4,key)
    if s.detail>2 then return end
    for side=-1,1,2 do
        s:flat(side*3.6,0.045,0,0.09,7.1,white)
        s:flat(0,0.045,side*3.5,7.2,0.09,white)
        s:flat(side*1.5,0.05,-1.4,0.08,4.4,white)
    end
    s:flat(0,0.05,0.8,3,0.08,white)
    s:box(0,2.9,-3.1,1.7,1.1,0.07,0xe3e0d6)
    s:box(0,1.5,-3.4,0.16,3,0.16,iron)
    if s.detail>1 then return end
    s:tube(0,2.58,-2.78,0,2.62,-2.78,0.25,0.25,s.detail==0 and 14 or 8,0xc9552f)
    s:box(0,2.72,-3.24,0.1,0.1,0.34,iron)
end}

-- A bar under a timber pergola, with stools, tables and planters.
Life.bar = {w=9,d=6.4,draw=function(s,_,roll)
    floor(s,9,6.4,planks)
    local on = s:at(0,0.12,0)
    for i=0,6 do on:box(0,2.62,-2.7+i*0.45,8.4,0.1,0.14,timber) end
    parasol(on,-2.8,0,1.7,fabrics[4])
    parasol(on,2.8,0,1.7,fabrics[4])
    on:box(0,0.55,-2.1,5.6,1.1,0.6,timber)
    on:box(0,1.12,-2.1,5.8,0.06,0.8,M.concrete+0xcfc8b8)
    if s.detail>2 then return end
    for a=-1,1,2 do
        for b=0,1 do on:box(a*4.1,1.3,-2.75+b*2.8,0.12,2.6,0.12,timber) end
        bed(on,a*3.9,2.8,1,0.5,roll)
    end
    if s.detail>1 then return end
    on:box(0,1,-2.95,5.4,2,0.3,timber)
    on:box(0,2.5,-1.9,5.2,0.05,0.05,glow)
    for i=-3,3 do on:tube(i*0.75,0,-1.4,i*0.75,0.74,-1.4,0.16,0.18,8,iron) end
    for i=-1,1 do meal(on,i*2.8,1.7,fabrics[4]) end
    festoon(on,8.7,6.1)
end}

-- Bare boards for a tidy roof.
Life.deck = function(w,d)
    return {w=w,d=d,draw=function(s) floor(s,w,d,planks) end}
end

-- Low stonecrop between pale gravel. Patches of other tones keep it from looking like a lawn.
Life.sedum = function(w,d)
    return {w=w,d=d,draw=function(s,_,roll)
        s:flat(0,0.05,0,w,d,M.grass+0x6c7642)
        for i=1,3 do
            local u,v = w*(0.16+0.2*roll()),d*(0.2+0.3*roll())
            s:flat((roll()-0.5)*(w-u),0.055+i*0.004,(roll()-0.5)*(d-v),u,v,M.grass+(i==1 and 0x8a5f45 or i==2 and 0x8d8a4a or 0x556339))
        end
    end}
end

return Life
