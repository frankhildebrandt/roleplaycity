local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Surface = require("games.linden.klint.airport.airfield.surface")
local Scuffs = require("games.linden.klint.airport.airfield.scuffs")
local Shape = require("games.linden.klint.airport.airfield.tug.shape")
local iron,dark,rubber = M.iron+0x353837,0x272a2b,0x1d1f20
local ochre,dusty,bare = M.iron+0xbd8a34,M.iron+0xa58446,0x8d8a80
local teal,ivory,red = M.iron+0x2f6a68,0xd8d0b8,0xa32c22
local seam,cable = 0x2a2520,0xc06a22

-- Trim, wheel arch and dust along the lower edge, then the painted panel with its rolled shoulder.
local bands = {dark,dark,dark,dusty,ochre,ochre,ochre,ochre}

-- One flank from the sill to the shoulder. The nose and the rear deck continue to the centre line.
local function column(x,side,part)
    local low,belt,width,flare = Shape.low(x),Shape.belt(x,part=="deck"),Shape.width(x),Shape.flare(x)
    local dust = math.min(math.max(low+0.075,0.47+0.035*math.sin(x*17)+0.02*math.sin(x*41)),belt-0.07)
    local row = {
        {x,low,side*(width-0.05)},{x,low,side*(width+flare)},{x,low+0.032,side*(width+flare)},
        {x,low+0.047,side*width},{x,dust,side*width},{x,belt-0.05,side*width},
        {x,belt-0.014,side*(width-0.014)},{x,belt,side*(width-0.05)},
    }
    if part~="cab" then row[9] = {x,belt+Shape.crown(x),0} end
    return row
end

local function flank(k,stations,side,part)
    local rows = {}
    for i,x in ipairs(stations) do rows[i] = column(x,side,part) end
    Surface.skin(k,rows,bands,side>0)
    return rows
end

-- Close the shell between both flanks at the nose or at the tail.
local function closing(k,left,right,flip)
    local rows = {{},{}}
    for j=2,8 do rows[1][j-1],rows[2][j-1] = left[j],right[j] end
    Surface.skin(k,rows,{unpack(bands,2)},flip)
end

local function shell(k)
    Surface.smooth(k,38,function()
        local nose,tub,deck = Shape.stations(k.detail)
        local a,b = flank(k,nose,1,"nose"),flank(k,nose,-1,"nose")
        closing(k,a[1],b[1],false)
        flank(k,tub,1,"cab")
        flank(k,tub,-1,"cab")
        a,b = flank(k,deck,1,"deck"),flank(k,deck,-1,"deck")
        closing(k,a[#a],b[#b],true)
    end)
end

-- Line the wheel arches. The cab also sees the front ones from inside.
local function housing(k,axle,side,inside)
    local outer,inner,wall = {},{},{}
    for i,p in ipairs(Shape.arch(axle,k.detail)) do
        outer[i] = {p[1],p[2],side*(Shape.width(p[1])-0.05)}
        inner[i] = {p[1],p[2],side*0.5}
        wall[i] = p[2]>Shape.sill+1e-6 and {p[1],Shape.sill,side*0.5} or inner[i]
    end
    Surface.skin(k,{outer,inner},rubber,side>0)
    Surface.skin(k,{inner,wall},rubber,side>0)
    if inside then
        Surface.skin(k,{outer,inner},dark,side<0)
        Surface.skin(k,{inner,wall},dark,side<0)
    end
end

local function chassis(k)
    k:box(-0.05,0.33,0,2.32,0.17,0.98,iron)
    for side=-1,1,2 do
        housing(k,Shape.front,side,true)
        housing(k,Shape.rear,side)
    end
    Surface.pad(k,-1.285,0.355,0,0.07,0.15,1.2,rubber,0.03,0.025,{plain=true})
    Surface.pad(k,1.16,0.4,0,0.05,0.12,1.26,rubber,0.02,0.014,{plain=true})
end

-- Bezel, reflector and glass of a round headlamp in the nose.
local function headlamp(k,z)
    local f = k:at(-1.279,0.67,z,-90)
    Surface.turn(f,0,0,0,{
        {-0.01,0.098},{0.022,0.094,dark},{0.027,0.082,M.iron+0xaaa698},{0.012,0.072,M.iron+0xaaa698},
        {0.02,0.045,M.glass+0xc9c6b4},{0.024,0,M.glass+0xc9c6b4},
    },k.detail==0 and 16 or 8)
end

local function nose(k)
    for side=-1,1,2 do
        headlamp(k,side*0.4)
        k:bevel(-1.272,0.535,side*0.45,0.02,0.045,0.13,0xb9691f,0.007)
    end
    local front = k:at(-1.2815,0,0,-90)
    k:box(-1.283,0.67,0,0.01,0.2,0.46,dark)
    if k.detail>0 then return end
    for i=-2,2 do k:box(-1.289,0.67+i*0.036,0,0.012,0.012,0.44,iron) end
    Scuffs.chips(front,0.001,bare,{{-0.31,0.795,0.07,0.012,8},{0.18,0.51,0.11,0.01,-4},{0.29,0.785,0.035,0.014,30}})
end

-- The bonnet over the traction battery, held by rubber latches and vented on both sides.
local function battery(k)
    Surface.pad(k,0.71,0.89,0,0.78,0.19,1.12,ochre,0.06,0.035)
    k:box(0.71,0.818,0,0.8,0.022,1.14,dark)
    for side=-1,1,2 do
        local f = side>0 and k or k:at(0,0,0,180)
        k:box(side*0.77,0.893,side*0.558,0.4,0.095,0.008,dark)
        if k.detail==0 then
            for i=-2,2 do f:box(side*0.77,0.895+i*0.019,0.565,0.38,0.007,0.014,iron) end
            for i=-1,1,2 do f:bevel(side*(0.71+i*0.3),0.845,0.566,0.035,0.075,0.022,rubber,0.007) end
        end
    end
    if k.detail>0 then return end
    k:bevel(0.41,0.991,0.3,0.12,0.018,0.17,dark,0.008)
    k:loop(0.75,0.994,0.14,0.16,0.13,0.011,cable,false,12)
    k:cord(0.011,cable,{0.43,1.005,0.28, 0.5,0.994,0.32, 0.6,0.994,0.32, 0.69,0.994,0.26})
end

-- Tow jaw with a drop pin, and the socket for the brake cable. The eye of the first cart rests on the lower plate.
local function jaw(k)
    local x,y = Shape.hitch.x,Shape.hitch.y
    k:bevel(1.17,y,0,0.04,0.17,0.16,iron,0.01)
    for side=-1,1,2 do k:box(x,y+side*0.034,0,0.12,0.016,0.13,iron) end
    if k.detail>0 then return end
    k:post(x,y-0.065,0,0.015,0.19,bare,0.015,8)
    k:loop(x,y+0.15,0,0.03,0.03,0.006,bare,true,8)
    k:box(1.183,0.52,0.1,0.034,0.05,0.05,dark)
end

-- Seams, the grab marks around the handle and a rubbed stripe in the island colour.
local function finish(k,side)
    local f = side>0 and k or k:at(0,0,0,180)
    local z = Shape.breadth
    Scuffs.stripe(f,side>0 and -0.45 or -0.2,side>0 and 0.2 or 0.45,0.635,0.058,z+0.003,teal,side*3+8)
    if k.detail>0 then return end
    for _,x in ipairs({Shape.door[1],Shape.door[2]}) do f:box(side*x,0.62,z,0.009,0.6,0.006,seam) end
    f:box(side*(Shape.door[1]+Shape.door[2])/2,0.325,z,0.65,0.008,0.006,seam)
    f:box(side*0.27,0.62,z,0.007,0.38,0.005,seam)
    Scuffs.chips(f,z+0.004,bare,{
        {side*0.06,0.79,0.085,0.009,12},{side*0.13,0.765,0.05,0.012,-24},{side*0.02,0.77,0.034,0.007,40},
        {side*-0.41,0.45,0.03,0.055,9},{side*-0.3,0.405,0.12,0.009,3},{side*0.17,0.4,0.018,0.06,-6},
        {side*0.31,0.72,0.05,0.011,-18},
    })
    Paint.face(f,side*1.12,0.7,Shape.width(1.12)+0.004,0.035,0.07,red)
end

local function lamps(k)
    for side=-1,1,2 do
        k:bevel(1.172,0.63,side*0.53,0.02,0.15,0.09,red,0.008)
        if k.detail==0 then k:box(1.184,0.66,side*0.53,0.004,0.045,0.07,ivory) end
    end
end

return function(k)
    shell(k)
    chassis(k)
    nose(k)
    battery(k)
    jaw(k)
    lamps(k)
    for side=-1,1,2 do finish(k,side) end
end
