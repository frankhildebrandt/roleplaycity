local M = require("games.linden.scenery.materials")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Scuffs = require("games.linden.klint.airport.airfield.scuffs")
local Shape = require("games.linden.klint.airport.airfield.tug.shape")
local ochre,iron = M.iron+0xbd8a34,M.iron+0x353837
local shell,seal,dark,steel = 0xc6c1b1,0x17191a,0x26292a,0xa7a59b
local pane = M.pane+0xdde6e4
local low,top = Shape.waist-0.01,1.745
local roof = 1.855

-- Foot and head of a pillar on the left side: X and Z below, X and Z above.
local screen = {-0.95,0.66,-0.8,0.61}
local post = {-0.468,0.675,-0.468,0.622}
local rear = {0.232,0.675,0.205,0.622}

local function at(pillar,y,offset)
    local t = (y-low)/(top-low)
    return pillar[1]+(pillar[3]-pillar[1])*t+offset,y,pillar[2]+(pillar[4]-pillar[2])*t
end

-- One glass pane, wound to face outwards, inside a continuous rubber seal.
local function glaze(k,a,b,c,d)
    k:tri(a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],pane)
    k:tri(a[1],a[2],a[3],c[1],c[2],c[3],d[1],d[2],d[3],pane)
    if k.detail>0 then return end
    k:cord(0.012,seal,{a[1],a[2],a[3],b[1],b[2],b[3],c[1],c[2],c[3],d[1],d[2],d[3],a[1],a[2],a[3]})
end

local function flank(k,side)
    local function point(pillar,y,offset)
        local x,_,z = at(pillar,y,offset)
        return {x,y,side*z}
    end
    local function window(front,back,bottom,first,last)
        local a,b = point(front,bottom,first),point(back,bottom,last)
        local c,d = point(back,top-0.04,last),point(front,top-0.04,first)
        if side<0 then a,b,c,d = b,a,d,c end
        glaze(k,a,b,c,d)
    end
    for _,pillar in ipairs({screen,post,rear}) do
        local w = pillar==post and 0.042 or 0.056
        Surface.beam(k,pillar[1],low,side*pillar[2],pillar[3],top,side*pillar[4],w,0.052,pillar==post and iron or ochre)
    end
    window(screen,post,low+0.03,0.032,-0.026)
    window(post,rear,low+0.05,0.053,-0.058)
    -- The door carries its own frame, set off from the pillars by a dark gap.
    for _,y in ipairs({low+0.035,top-0.03}) do
        local a,b = point(post,y,0.03),point(rear,y,-0.036)
        Surface.beam(k,a[1],y,a[3]+side*0.006,b[1],y,b[3]+side*0.006,0.034,0.046,ochre)
    end
    for _,edge in ipairs({{post,0.038},{rear,-0.044}}) do
        local a,b = point(edge[1],low,edge[2]),point(edge[1],top-0.02,edge[2])
        Surface.beam(k,a[1],low,a[3]+side*0.006,b[1],b[2],b[3]+side*0.006,0.026,0.046,ochre)
    end
end

-- A steel bar in a dark recess. Hands have worn the paint around it and the grab rail beside the door.
local function handles(k,side)
    local f = side>0 and k or k:at(0,0,0,180)
    local z = Shape.breadth
    k:bevel(0.1,0.865,side*z,0.16,0.066,0.012,dark,0.005)
    f:rod(side*0.04,0.872,z+0.021,side*0.155,0.872,z+0.021,0.0095,steel,6)
    if k.detail>0 then return end
    for _,x in ipairs({0.04,0.155}) do f:rod(side*x,0.872,z,side*x,0.872,z+0.021,0.008,steel,4) end
    f:rod(side*0.126,0.838,z+0.004,side*0.126,0.838,z+0.011,0.009,steel,6)
    f:cord(0.0105,steel,{side*-0.5,1.06,0.69, side*-0.5,1.09,0.722, side*-0.5,1.5,0.7, side*-0.5,1.53,0.665})
    for _,y in ipairs({0.45,0.83}) do f:rod(side*-0.462,y-0.035,z+0.006,side*-0.462,y+0.035,z+0.006,0.012,iron,6) end
    Scuffs.chips(f,z+0.003,0x9a8f76,{{side*0.1,0.822,0.12,0.018,4},{side*0.02,0.852,0.026,0.06,-8}})
end

local function mirror(k,side)
    local f = k:at(-0.93,1.42,side*0.655)
    f:rod(0.02,0.11,0,-0.05,0.09,side*0.08,0.009,dark,4)
    f:rod(0.02,-0.12,0,-0.05,-0.09,side*0.08,0.009,dark,4)
    f:bevel(-0.05,0,side*0.082,0.035,0.24,0.1,dark,0.012)
    f:box(-0.031,0,side*0.082,0.004,0.21,0.082,M.glass+0x78868a)
end

local function windscreen(k)
    local x,_,z = at(screen,low+0.03,0)
    local u,v,w = at(screen,top-0.04,0)
    z,w = z-0.03,w-0.03
    glaze(k,{x,low+0.03,-z},{x,low+0.03,z},{u,v,w},{u,v,-w})
    Surface.beam(k,-0.948,low+0.012,-0.65,-0.948,low+0.012,0.65,0.05,0.05,ochre)
    if k.detail>0 then return end
    for _,s in ipairs({-0.42,0.12}) do
        k:rod(-0.972,1.012,s,-0.905,1.3,s+0.2,0.006,seal,4)
        k:rod(-0.936,1.17,s-0.02,-0.868,1.47,s+0.33,0.007,seal,4)
    end
end

local function bulkhead(k)
    local x,_,z = at(rear,1.02,0.012)
    local u,v,w = at(rear,top-0.04,0.012)
    k:bevel(0.245,0.915,0,0.05,0.21,1.4,ochre,0.012)
    z,w = z-0.03,w-0.03
    glaze(k,{x,1.035,z},{x,1.035,-z},{u,v,-w},{u,v,w})
end

-- The moulded cap overhangs the seals. Its amber lamp sits in a rubber collar behind a steel guard ring.
local function crown(k)
    k:box(-0.3,1.755,0,1.1,0.03,1.27,seal)
    Surface.pad(k,-0.3,1.81,0,1.22,0.09,1.4,shell,0.11,0.035)
    k:box(-0.3,1.738,0,1.02,0.006,1.18,0x8d8a80)
    local f = k:at(0.02,roof,0.36)
    local sides = k.detail==0 and 14 or 8
    f:post(0,-0.004,0,0.071,0.02,seal,0.064,sides)
    f:post(0,0.016,0,0.05,0.072,0x18ef9f32,0.043,sides)
    f:post(0,0.088,0,0.043,0.008,0x18ef9f32,0.027,sides)
    if k.detail>0 then return end
    f:loop(0,0.056,0,0.064,0.064,0.0045,steel,false,14)
    for i=1,4 do
        local a = i*math.pi/2+math.pi/4
        f:rod(0.063*math.cos(a),0.014,0.063*math.sin(a),0.063*math.cos(a),0.058,0.063*math.sin(a),0.0045,steel,4)
    end
end

return function(k)
    for side=-1,1,2 do
        flank(k,side)
        handles(k,side)
        mirror(k,side)
    end
    windscreen(k)
    bulkhead(k)
    crown(k)
end
