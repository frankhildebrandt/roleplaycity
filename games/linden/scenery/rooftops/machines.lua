-- Air, pipes and aerials. Housings and ducts stay from afar as plain boxes, bars, feet and blades only show up close.
local M = require("games.linden.scenery.materials")
local Machines = {}
local iron,zinc,pale = M.iron+0x31383a,M.iron+0x858c8c,M.iron+0xb3b8b5
local dark,rail,cable = M.iron+0x23292b,M.iron+0x4b5354,M.iron+0x3a4143
local housings = {M.iron+0xa7ada9,M.iron+0x959b94,M.iron+0xb7b6aa}

local function pick(list,roll) return list[1+math.floor(roll()*#list)] end

-- A round opening in the lid with its guard. From afar it is a dark square of the same area.
local function fan(s,x,y,z,r)
    if s.detail>1 then return s:flat(x,y+0.012,z,1.7*r,1.7*r,dark) end
    s:tube(x,y,z,x,y+0.14,z,r,r*0.96,s.detail==0 and 14 or 8,zinc)
    if s.detail>0 then return s:flat(x,y+0.15,z,1.3*r,1.3*r,dark) end
    s:tube(x,y+0.14,z,x,y+0.15,z,r*0.84,r*0.84,12,dark)
    s:box(x,y+0.17,z,1.8*r,0.02,0.04,zinc)
    s:box(x,y+0.17,z,0.04,0.02,1.8*r,zinc)
end

local function grille(s,x,y,z,w,h)
    s:face(x,y,z,w,h,dark)
    if s.detail>0 then return end
    for i=1,5 do s:face(x,y-h/2+h*i/6,z+0.012,w,0.035,zinc) end
end

-- Condensers stand side by side on two rails.
local function coolers(count)
    local w = count*1.75
    return {w=w+0.3,d=1.9,draw=function(s,_,roll)
        local color,low = pick(housings,roll),s.detail>1 and 0 or 0.3
        for i=1,count do
            local x = (i-(count+1)/2)*1.75
            s:box(x,(low+1.6)/2,0,1.45,1.6-low,1.5,color)
            fan(s,x,1.6,0,0.56)
            if s.detail<2 then grille(s,x,0.92,0.765,1.2,0.84) end
        end
        if s.detail>1 then return end
        for side=-1,1,2 do s:box(0,0.15,side*0.5,w+0.2,0.3,0.16,rail) end
    end}
end
Machines.cooler,Machines.coolers = coolers(1),coolers(2)

-- A long chiller with two rows of fans on short legs.
Machines.chiller = {w=2.6,d=2.9,draw=function(s,_,roll)
    local low = s.detail>1 and 0 or 0.5
    s:box(0,(low+2)/2,0,2.4,2-low,2.8,pick(housings,roll))
    for i=-1,1,2 do
        for side=-1,1,2 do fan(s,side*0.58,2,i*0.625,0.5) end
    end
    if s.detail>1 then return end
    for a=-1,1,2 do
        for b=-1,1,2 do s:box(a*1.05,0.25,b*1.2,0.14,0.5,0.14,rail) end
        s:box(a*1.215,1.2,0,0.03,1,2.3,dark)
    end
    grille(s,0,1.25,1.412,2,1.1)
end}

-- A duct climbs out of the roof, runs along on feet and dives back into a curb.
local function duct(length)
    return {w=1.5,d=length+1,draw=function(s)
        local half = length/2
        s:box(0,1.05,0,0.9,0.7,length,zinc)
        s:box(0,0.35,half-0.4,0.9,0.7,0.8,zinc)
        s:box(0,0.35,0.5-half,1.3,0.7,1,pale)
        if s.detail>1 then return end
        for i=1,math.floor(length/1.6) do
            local z = -half+i*1.6
            if z<half-0.9 then
                s:box(0,1.05,z,1,0.8,0.07,pale)
                for side=-1,1,2 do s:box(side*0.4,0.35,z,0.07,0.7,0.07,rail) end
            end
        end
    end}
end
Machines.duct,Machines.trunk = duct(4.5),duct(8)

-- Caps, pipes and a goose neck. They are too small to matter from afar.
Machines.vents = {w=2.4,d=1.6,draw=function(s,_,roll)
    if s.detail>1 then return end
    local sides = s.detail==0 and 8 or 5
    for i=-1,1 do
        local z,h,r = (roll()-0.5)*0.9,0.5+roll()*0.7,0.1+roll()*0.12
        s:tube(i*0.8,0,z,i*0.8,h,z,r,r,sides,zinc)
        if roll()<0.6 then s:tube(i*0.8,h,z,i*0.8,h+0.16,z,r*1.9,r*0.7,sides,pale)
        else s:tube(i*0.8,h,z,i*0.8,h+0.34,z,r*1.5,r*1.5,sides,iron) end
    end
end}

-- Two pipes on sleepers.
Machines.pipes = {w=0.9,d=7,draw=function(s)
    if s.detail>1 then return end
    for side=-1,1,2 do s:tube(side*0.17,0.3,-3.4,side*0.17,0.3,3.4,0.09,0.09,s.detail==0 and 8 or 5,side<0 and zinc or cable) end
    for i=-2,2 do s:box(0,0.1,i*1.5,0.8,0.2,0.16,rail) end
    s:box(0,0.3,3.4,0.6,0.6,0.35,pale)
end}

Machines.hatch = {w=1.3,d=1.3,draw=function(s)
    if s.detail>1 then return end
    s:box(0,0.2,0,1.1,0.4,1.1,rail)
    s:box(0,0.44,0,1.24,0.08,1.24,zinc)
end}

-- Both dishes look the same way.
Machines.dishes = {w=2.2,d=1.1,quarter=0,draw=function(s,_,roll)
    if s.detail>1 then return end
    for i=-1,1,2 do
        local x,r = i*0.55,0.3+roll()*0.16
        s:tube(x,0,0,x,0.85,0,0.035,0.035,5,iron)
        s:tube(x,0.9,0,x+0.04,1,0.12,r*0.5,r,s.detail==0 and 12 or 8,pale)
        if s.detail==0 then s:tube(x,0.75,0.1,x+0.1,1.15,0.5,0.018,0.018,4,iron) end
    end
end}

Machines.aerial = {w=0.9,d=0.9,draw=function(s,_,roll)
    if s.detail>1 then return end
    local h = 3+roll()*2.4
    s:tube(0,0,0,0,h,0,0.05,0.03,5,zinc)
    for i=0,3 do s:box(0,h-0.25-i*0.3,0,1.3-i*0.22,0.035,0.035,iron) end
    s:box(0,0.12,0,0.5,0.24,0.5,rail)
end}

-- Flat panels in tilted rows.
local cell,backing,line = M.lacquer+0x17233a,M.iron+0x6f7678,0x6f7d90
local function solar(rows,length)
    return {w=length+0.2,d=rows*1.75,quarter=0,draw=function(s)
        for i=1,rows do
            local z = (i-(rows+1)/2)*1.75
            local a,b = length/2,0.62
            local low,high = {0.18,z+b},{0.68,z-b}
            s:quad({-a,low[1],low[2]},{a,low[1],low[2]},{a,high[1],high[2]},{-a,high[1],high[2]},cell)
            s:quad({a,0.02,high[2]},{-a,0.02,high[2]},{-a,high[1],high[2]},{a,high[1],high[2]},backing)
            if s.detail==0 then
                for j=1,math.floor(length/1.1)-1 do
                    local x = -a+j*1.1
                    s:quad({x-0.018,low[1]+0.01,low[2]},{x+0.018,low[1]+0.01,low[2]},{x+0.018,high[1]+0.01,high[2]},{x-0.018,high[1]+0.01,high[2]},line)
                end
            end
        end
    end}
end
Machines.solar,Machines.array = solar(3,5.5),solar(5,8.8)

-- Louvres on all four sides hide the machines. Only their fans show from above.
Machines.screen = {w=4.4,d=3.2,draw=function(s,look)
    local color = look.screen or rail
    s:box(0,0.7,0,4.2,1.4,3,color)
    s:flat(0,1.414,0,3.6,2.4,dark)
    for side=-1,1,2 do s:flat(side*0.85,1.428,0,1.2,1.7,rail) end
    if s.detail>1 then return end
    for i=1,5 do
        for side=-1,1,2 do
            s:box(0,i*0.27,side*1.52,4.3,0.06,0.07,color)
            s:box(side*2.12,i*0.27,0,0.07,0.06,3.1,color)
        end
    end
end}

return Machines
