local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Repairs = require("games.linden.scenery.traces.models.repairs")
local Profile = require("games.linden.klint.lanes.profile")
local road = Profile.road
local Paving = {}
local frequency = {freight=38,mill=24,tenement=19,estate=16,quay=14,loft=11,finance=4,luxury=3,park=3}
local growth = {freight=6,mill=9,tenement=12,estate=10,quay=7,loft=6,finance=1,luxury=1,park=12}
local seam = M.asphalt+0x282522
local patches = {Repairs.plattentausch,Repairs.nahtverguss,Repairs.stopfbeton,Repairs.kabelschlitz}
local blades = M.palette(M.leaves,{0x4a5a32,0x758644,0x909e51})
local dry = M.palette(M.leaves,{0x635c35,0x958347,0xada35e})
local rubber, dust = M.wear+0x494741,M.wear+0x635e55
local soil, moss = M.soil+0x49432d,M.soil+0x575637
local ochre = M.concrete+0xc39553
local worn,shade = M.concrete+0xd1a35e,M.concrete+0xb38146

-- Five transverse ribs rise six millimetres from the cast plate. Both ends taper into the surface.
function Paving.tactile(k,x,z)
    local y,h = 0.153,0.159
    local a,b = x-0.733,x+0.733
    local l,r = a+0.024,b-0.024
    Paint.sheet(k,x,y,z,1.51,0.45,ochre)
    for i=-2,2 do
        local v = z+i*0.09
        local lo,hi = v-0.026,v+0.026
        k:tri(a,y,lo, l,h,v, r,h,v,worn)
        k:tri(a,y,lo, r,h,v, b,y,lo,worn)
        k:tri(l,h,v, a,y,hi, b,y,hi,shade)
        k:tri(l,h,v, b,y,hi, r,h,v,shade)
        k:tri(a,y,lo, a,y,hi, l,h,v,ochre)
        k:tri(b,y,hi, b,y,lo, r,h,v,ochre)
    end
end

-- A small rosette grows along the open joint. Each blade folds up from a root on the seam.
local function weeds(k,seed,style)
    local colors = (style=="mill" or style=="freight" or seed%5==1) and dry or blades
    local size = 0.078+seed%5*0.014
    k:tri(0,0.009,0, -0.008,0,-0.127, -0.036,0,0.029,soil)
    k:tri(0,0.009,0, -0.036,0,0.029, 0.006,0,0.177,moss)
    k:tri(0,0.009,0, 0.006,0,0.177, 0.031,0,-0.043,soil)
    k:tri(0,0.009,0, 0.031,0,-0.043, -0.008,0,-0.127,soil)
    for i=1,4+seed%3 do
        local a = seed+i*2.4
        local reach = size*(0.65+(seed+i*3)%7*0.061)
        local x,z = reach*math.cos(a),reach*math.sin(a)
        local root,h = (i%3-1)*0.024,size*(0.39+i%3*0.26)
        local u,v = x*0.49,root+z*0.49
        local ridge = size*(0.64+i%3*0.109)
        local left,right = ridge-size*0.093,ridge-size*0.147
        k:tri(0,0,root, u-z*0.14,left,v+x*0.14, u,ridge,v,colors[1])
        k:tri(u,ridge,v, u-z*0.14,left,v+x*0.14, x,h,root+z,colors[2])
        k:tri(0,0,root, u,ridge,v, u+z*0.14,right,v-x*0.14,colors[2])
        k:tri(u,ridge,v, x,h,root+z, u+z*0.14,right,v-x*0.14,colors[2+i%2])
    end
end

-- A heel pivots towards the crossing and the following step leaves only part of its tread.
local function scuff(k)
    local y = 0.006
    k:tri(-0.186,y,-0.037, -0.086,y,0.028, -0.053,y,0.001,dust)
    k:tri(-0.086,y,0.028, 0.049,y,0.044, -0.053,y,0.001,rubber)
    k:tri(-0.053,y,0.001, 0.049,y,0.044, 0.044,y,0.012,rubber)
    k:tri(0.044,y,0.012, 0.049,y,0.044, 0.126,y,0.019,dust)
    Paint.sheet(k,-0.015,y,-0.022,0.146,0.011,dust,-7)
    Paint.sheet(k,0.63,y,-0.18,0.059,0.081,dust,9)
    for i=0,2 do Paint.sheet(k,0.46+i*0.032,y,-0.153,0.016,0.071+i*0.009,dust,9) end
end

-- Continue the saw cut over the sloping stone to the exact end of the cable trench.
local function trench(k)
    Repairs.kabelschlitz(k:at(0,0,1.16,90))
    k:tri(-0.115,0.037,0.042, -0.115,0.005,0.335, 0.115,0.005,0.335,seam)
    k:tri(-0.115,0.037,0.042, 0.115,0.005,0.335, 0.115,0.037,0.042,seam)
end

-- A settlement crack starts at a joint and forks into a finer hairline.
function Paving.crack(k,seed)
    local z = 0.19+seed%5*0.073
    Paint.stroke(k,0.005,0.029,seam,{-1,0,-0.65,0.05,-0.37,z,0.04,z-0.07,0.17,z,0.61,z-0.24})
    Paint.stroke(k,0.005,0.015,seam,{-0.37,z,-0.31,z+0.23,-0.12,z+0.31,-0.05,z+0.49})
end

-- Match the existing pothole repairs on the opposite side of the harbour streets.
function Paving.lane(k,p,road)
    local seed = math.floor(p.x*17+p.z*31)
    if seed%13==0 then
        Repairs.nahtverguss(k:at(0,road,-1.68,seed%70-35))
    elseif p.worn and seed%4==0 then
        Paving.crack(k:at(0,road,-1.97,seed%32-16),seed)
    end
end

-- Decorate one full slab or return true to cut the kerb beside it instead.
function Paving.slab(k,s,t,x,step,seed,style,first)
    local chance = frequency[style]
    if not chance then return end
    local roll = (seed*37+math.floor(x*19))%101
    if roll>=chance then
        if x==Profile.past and seed%5<3 then
            local yaw = (s==1 and 0 or 180)-s*t*(6+seed%20)
            local inset = (s==t and 1.5 or 1.34)+seed%5*0.024
            scuff(k:at((x+0.51+seed%4*0.11)*s,0.15,(road+inset)*t,yaw))
        elseif not first and roll<chance+growth[style] then
            -- Grow by the kerb at park edges and near the crossing, clear of the bridge piers.
            -- Along shopfronts the other end of the joint lies behind furniture and tree grates.
            local kerb = style=="park" or x<Profile.past+6
            local edge = kerb and road+0.53+seed%4*0.051 or Profile.slab-0.39+seed%4*0.015
            weeds(k:at(x*s,0.15,edge*t,t==1 and 0 or 180),seed,style)
        end
        return
    end
    local center = (x+step)*s
    if style=="luxury" or style=="finance" or style=="park" then
        Paint.sheet(k,center,0.154,(road+1.14)*t,step*2-0.04,1.62,M.flags+0x8c877c)
    elseif seed%3==0 then
        return true
    elseif seed%3==1 then
        local inset = s==t and 0.88 or 1.44
        Paving.crack(k:at((x+1.01)*s,0.15,(road+inset)*t,s==1 and 0 or 180),seed)
    else
        local repair = patches[math.floor(seed/7)%#patches+1]
        if repair==Repairs.kabelschlitz then
            trench(k:at(center,0.15,road*t,t==1 and 0 or 180))
            return
        end
        if repair==Repairs.plattentausch and (style=="tenement" or style=="estate") then
            repair = Repairs.falschesformat
        end
        repair(k:at(center,0.15,(road+0.9+seed%5*0.11)*t,seed%2*180))
    end
end

return Paving
