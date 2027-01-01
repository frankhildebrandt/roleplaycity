-- The small houses on a roof: stair heads, lift rooms, chimneys and timber tanks. Their outline stays from every distance.
local M = require("games.linden.scenery.materials")
local Houses = {}
local iron,zinc,felt = M.iron+0x343b3c,M.iron+0x7c8385,M.asphalt+0x3c4144
local brick,clay,warm = M.exterior(M.brick)+0x74473a,0x9a5a3e,0x18ffd9a0
local timbers = {M.exterior(M.planks)+0x634637,M.exterior(M.planks)+0x77604c,M.exterior(M.planks)+0x55483f}
local lids = {zinc,M.iron+0x6a6e69,M.iron+0xa3a8a5}

local function louvre(s,x,y,z,w,h)
    s:face(x,y,z,w,h,iron)
    if s.detail>0 then return end
    for i=0,math.floor(h/0.17)-1 do s:box(x,y-h/2+0.1+i*0.17,z+0.03,w,0.05,0.07,zinc) end
end

local function door(s,x,z)
    s:box(x,1.04,z+0.02,1.14,2.12,0.1,iron)
    s:face(x,1.02,z+0.075,0.96,2,zinc)
    s:box(x,2.3,z+0.17,0.34,0.14,0.28,warm)
    if s.detail>0 then return end
    s:box(x+0.36,1.02,z+0.12,0.05,0.16,0.07,iron)
    s:box(x,0.07,z+0.42,1.3,0.14,0.8,M.concrete+0x807d74)
end

-- The roof over the stair falls towards the door or lies flat.
Houses.stairhead = {w=3.3,d=6.1,draw=function(s,look,roll)
    local back = roll()<0.55 and 2.55 or 1.35
    local wall = look.wall
    s:quad({-1.5,0,2.2},{1.5,0,2.2},{1.5,2.55,2.2},{-1.5,2.55,2.2},wall)
    s:quad({1.5,0,-2.2},{-1.5,0,-2.2},{-1.5,back,-2.2},{1.5,back,-2.2},wall)
    s:quad({1.5,0,2.2},{1.5,0,-2.2},{1.5,back,-2.2},{1.5,2.55,2.2},wall)
    s:quad({-1.5,0,-2.2},{-1.5,0,2.2},{-1.5,2.55,2.2},{-1.5,back,-2.2},wall)
    s:quad({-1.65,2.6,2.4},{1.65,2.6,2.4},{1.65,back+0.05,-2.35},{-1.65,back+0.05,-2.35},felt)
    if s.detail>1 then return end
    s:box(0,2.5,2.34,3.3,0.18,0.1,zinc)
    for side=-1,1,2 do
        local x = side*1.6
        local low,high = {x-0.06,back-0.06,-2.35},{x+0.06,back-0.06,-2.35}
        s:quad({x-0.06,2.66,2.4},{x+0.06,2.66,2.4},{high[1],back+0.11,-2.35},{low[1],back+0.11,-2.35},zinc)
    end
    door(s,0.2,2.2)
end}

Houses.lift = {w=4.3,d=6.7,draw=function(s,look,roll)
    s:box(0,1.5,0,4,3,5,look.wall)
    s:box(0,3.08,0,4.3,0.16,5.3,zinc)
    s:box(0.3,3.75,-0.7,2.6,1.2,2.8,look.wall)
    s:box(0.3,4.4,-0.7,2.8,0.12,3,felt)
    if s.detail>1 then return end
    door(s,-0.8,2.5)
    louvre(s,1,1.9,2.53,1.3,1.1)
    s:tube(1.6,3.16,1.8,1.6,4+roll()*0.6,1.8,0.09,0.09,6,zinc)
    if s.detail>0 then return end
    for i=0,9 do s:box(2.07,0.35+i*0.3,1.4,0.05,0.04,0.46,iron) end
    for side=-1,1,2 do s:box(2.08,1.7,1.4+side*0.24,0.05,3.4,0.05,iron) end
end}

-- A low shaft with a louvred hood for the air of the whole house.
Houses.shaft = {w=2.4,d=2.4,draw=function(s,look)
    s:box(0,0.8,0,1.9,1.6,1.9,look.wall)
    s:box(0,1.68,0,2.2,0.16,2.2,zinc)
    if s.detail>1 then return end
    s:box(0,1.95,0,1.3,0.38,1.3,iron)
    s:box(0,2.18,0,1.6,0.08,1.6,zinc)
    louvre(s,0,0.95,0.97,1.3,0.9)
end}

local function stack(pots)
    return {w=0.62*pots+0.5,d=0.95,draw=function(s,look,roll)
        local w,h = 0.62*pots+0.3,1.5+roll()*1.1
        s:box(0,h/2,0,w,h,0.72,brick)
        s:box(0,h+0.07,0,w+0.18,0.14,0.9,look.trim)
        if s.detail>1 then return end
        for i=1,pots do
            local x = (i-(pots+1)/2)*0.62
            s:tube(x,h+0.14,0,x,h+0.55+(i%2)*0.16,0,0.15,0.12,s.detail==0 and 10 or 6,clay)
        end
        if s.detail==0 then s:box(0,0.1,0,w+0.14,0.2,0.86,M.iron+0x555d5e) end
    end}
end
Houses.stack,Houses.stacks = stack(2),stack(4)

-- Staves under iron hoops on a steel frame. Some lids have weathered pale.
local function tank(radius,height)
    local w = 2*radius+0.5
    return {w=w,d=w,draw=function(s,_,roll)
        local sides = s.detail==0 and 24 or s.detail==1 and 14 or 8
        local wood,lid = timbers[1+math.floor(roll()*3)],lids[1+math.floor(roll()*3)]
        local low = 1.7+roll()
        local high,leg = low+height,radius*0.6
        s:tube(0,low,0,0,high,0,radius,radius,sides,wood)
        s:tube(0,high,0,0,high+radius*0.62,0,radius*1.09,0,sides,lid)
        if s.detail>1 then
            s:box(0,low/2,0,radius,low,radius,iron)
            return
        end
        for a=-1,1,2 do
            for b=-1,1,2 do
                s:box(a*leg,low/2,b*leg,0.16,low,0.16,iron)
                s:tube(a*leg,0,b*leg,-a*leg,low,b*leg,0.05,0.05,4,iron)
            end
            s:box(0,low-0.1,a*leg,2*radius,0.2,0.2,iron)
        end
        for i=0,3 do
            local y = low+0.2+i*(height-0.4)/3.4
            s:tube(0,y,0,0,y+0.08,0,radius+0.03,radius+0.03,sides,iron)
        end
        s:tube(0,0,0,0,low,0,0.16,0.16,6,zinc)
        if s.detail>0 then return end
        for i=0,math.floor(high/0.34)-1 do s:box(0,0.3+i*0.34,radius+0.14,0.42,0.035,0.035,iron) end
        for side=-1,1,2 do s:box(side*0.22,high/2,radius+0.14,0.045,high,0.045,iron) end
    end}
end
Houses.tank,Houses.keg = tank(1.8,3.9),tank(1.35,2.9)

return Houses
