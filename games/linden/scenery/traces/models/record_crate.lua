local M = require("games.linden.scenery.materials")
local wood,lining,brass,plate = M.planks+0x6a4838,0x2f211c,0xc79f5e,0x2a2229
local vinyl,shine,gold,coral = 0x14151b,0x343641,0xd2a75c,0xb9553c
local cream,aubergine,ink,green = 0xe6d9b8,0x312f3d,0xc4d2ba,0x1f4a42
local sin,cos,rad = math.sin,math.cos,math.rad
local width,depth,height,board,floor = 0.1912,0.1545,0.1765,0.017,0.012
local half,tall = 0.1575,0.3215

-- Corners run counterclockwise as seen from the visible side.
local function quad(k,color,a,b,c,d,e,f,g,h,i,j,l,m)
    k:tri(a,b,c,d,e,f,g,h,i,color)
    k:tri(a,b,c,g,h,i,j,l,m,color)
end

local function level(k,color,x0,x1,y,z0,z1)
    quad(k,color,x0,y,z1,x1,y,z1,x1,y,z0,x0,y,z0)
end

-- Upright faces across and along the crate. "s" is the side they look to.
local function across(k,color,x0,x1,y0,y1,z,s)
    if s<0 then x0,x1 = x1,x0 end
    quad(k,color,x0,y0,z,x1,y0,z,x1,y1,z,x0,y1,z)
end

local function along(k,color,x,y0,y1,z0,z1,s)
    if s>0 then z0,z1 = z1,z0 end
    quad(k,color,x,y0,z0,x,y0,z1,x,y1,z1,x,y1,z0)
end

-- A cheek with a slot to carry the crate. Its lining faces inwards only, so the sleeves show through the slot.
local function cheek(k,s)
    local x,w,low,high,grip = s*width,s*(width-board),0.101,0.139,0.052
    along(k,wood,x,0,low,-depth,depth,s)
    along(k,wood,x,high,height,-depth,depth,s)
    for e=-1,1,2 do
        along(k,wood,x,low,high,math.min(e*grip,e*depth),math.max(e*grip,e*depth),s)
        across(k,wood,math.min(x,w),math.max(x,w),low,high,e*grip,-e)
    end
    level(k,wood,math.min(x,w),math.max(x,w),low,-grip,grip)
    level(k,wood,math.min(x,w),math.max(x,w),height,-depth,depth)
    along(k,lining,w,floor,height,board-depth,depth-board,-s)
end

-- Folded brass guards the corners. The label holder is a little stronger on the front.
local function wall(k,s)
    local w,d,b = width-board,s*(depth-board),s*(depth+0.0008)
    across(k,wood,-w,w,0,height,s*depth,s)
    across(k,lining,-w,w,floor,height,d,-s)
    level(k,wood,-w,w,height,math.min(s*depth,d),math.max(s*depth,d))
    for e=-1,1,2 do
        across(k,brass,math.min(e*0.174,e*0.192),math.max(e*0.174,e*0.192),0,height+0.0005,b,s)
        along(k,brass,e*0.192,0,height+0.0005,math.min(s*0.137,b),math.max(s*0.137,b),e)
    end
    across(k,brass,-0.045,0.045,0.066,0.106,s>0 and 0.1564 or -0.1552,s)
    across(k,plate,-0.041,0.041,0.07,0.102,s>0 and 0.1576 or -0.1559,s)
end

-- Lighten a printed cover towards the bare board where it is folded.
local function worn(color)
    local r,g,b = math.floor(color/0x10000),math.floor(color/0x100)%0x100,color%0x100
    local function mix(c,to) return math.floor(c+(to-c)*0.24) end
    return mix(r,0xe0)*0x10000+mix(g,0xcf)*0x100+mix(b,0xac)
end

-- Sleeves in contact, from front to back as {colour, thickness, shift, height}. They tip by "lean" towards +Z and by
-- "roll" onto one corner, and always stand on the floor. Each fold runs over to the next sleeve without a gap.
-- Return a brush for flat shapes on both outer covers.
local function stack(k,x,z,lean,roll,sleeves)
    local sl,cl,sr,cr = sin(rad(lean)),cos(rad(lean)),sin(rad(roll)),cos(rad(roll))
    local thick = 0
    for _,sleeve in ipairs(sleeves) do thick = thick+sleeve[2] end
    local lift = floor+math.max(0,-thick*sl)+(half+0.003)*math.abs(sr)*cl
    local function at(u,v,n)
        local up = u*sr+v*cr
        return x+u*cr-v*sr,lift+up*cl-n*sl,z+up*sl+n*cl
    end
    -- "lift" raises the ink off the front cover, a negative one off the back cover.
    local function paint(color,lift,u0,v0,u1,v1,u2,v2,u3,v3)
        local n = lift>0 and lift or lift-thick
        if lift<0 then u0,v0,u2,v2 = u2,v2,u0,v0 end
        local a,b,c = at(u0,v0,n)
        local g,h,i = at(u2,v2,n)
        local d,e,f = at(u1,v1,n)
        k:tri(a,b,c,d,e,f,g,h,i,color)
        if u3 then
            d,e,f = at(u3,v3,n)
            k:tri(a,b,c,g,h,i,d,e,f,color)
        end
    end
    local n = 0
    for i,sleeve in ipairs(sleeves) do
        local color,step,u,v = unpack(sleeve)
        local after = sleeves[i+1] or sleeve
        local p,q,m = after[3],after[4],n-step
        local function edge(tint,a,b,c,d,e,f,g,h)
            local x0,y0,z0 = at(a,b,n)
            local x1,y1,z1 = at(c,d,n)
            local x2,y2,z2 = at(e,f,m)
            local x3,y3,z3 = at(g,h,m)
            quad(k,tint,x0,y0,z0,x1,y1,z1,x2,y2,z2,x3,y3,z3)
        end
        edge(worn(color),u-half,v+tall,u+half,v+tall,p+half,q+tall,p-half,q+tall)
        edge(color,u+half,v+tall,u+half,0,p+half,0,p+half,q+tall)
        edge(i%2==0 and 0xb9a27c or 0xcdbb97,u-half,0,u-half,v+tall,p-half,q+tall,p-half,0)
        n = m
    end
    local first,last = sleeves[1],sleeves[#sleeves]
    local function cover(sleeve,n,s)
        local a,b,c = at(sleeve[3]-s*half,0,n)
        local d,e,f = at(sleeve[3]+s*half,0,n)
        local g,h,i = at(sleeve[3]+s*half,sleeve[4]+tall,n)
        quad(k,sleeve[1],a,b,c,d,e,f,g,h,i,at(sleeve[3]-s*half,sleeve[4]+tall,n))
    end
    cover(first,0,1)
    cover(last,-thick,-1)
    return paint
end

-- Part of a disc whose straight lower edge stays hidden in the crate.
local function disc(paint,color,lift,x,y,r,steps,other)
    local function rim(i)
        local a = rad(-20+i*220/steps)
        return x+r*cos(a),y+r*sin(a)
    end
    for i=1,steps do
        local u,v = rim(i-1)
        paint(i>steps/2 and other or color,lift,x,y,u,v,rim(i))
    end
    local u,v = rim(steps)
    paint(color,lift,x,y,u,v,rim(0))
end

-- A record leans on the front cover. A printed ring follows the corners of its edge.
local function record(paint)
    local y,r = 0.1475,0.1475
    for i=2,7 do
        local a,b = rad(i*22-20),rad(i*22+2)
        paint(i<6 and cream or gold,0.0008,0.1515*cos(a),y+0.1515*sin(a),0.1555*cos(a),y+0.1555*sin(a),
            0.1555*cos(b),y+0.1555*sin(b),0.1515*cos(b),y+0.1515*sin(b))
    end
    disc(paint,vinyl,0.0022,0,y,r,10,vinyl)
    for _,a in ipairs({41,52,129}) do
        local b = rad(a+7)
        a = rad(a)
        paint(shine,0.0028,0,y,0.97*r*cos(a),y+0.97*r*sin(a),0.97*r*cos(b),y+0.97*r*sin(b))
    end
    disc(paint,gold,0.0034,0,y,0.05,6,coral)
    paint(vinyl,0.004,-0.004,y-0.0025,0.004,y-0.0025,0,y+0.004)
end

-- The level meter of Signal Records rises from the rim of the crate.
local function levels(paint)
    for i,v in ipairs({0.197,0.231,0.216,0.267,0.245,0.222,0.192}) do
        local u = (i-4)*0.036
        paint(i==4 and gold or ink,-0.0008,u-0.0105,0.146,u+0.0105,0.146,u+0.0105,v,u-0.0105,v)
    end
    paint(gold,-0.0008,-0.1185,0.288,0.1185,0.288,0.1185,0.2905,-0.1185,0.2905)
end

-- Two stacks rest against opposite walls. Three sleeves in between show where somebody has been browsing.
return function(k)
    level(k,lining,board-width,width-board,floor,board-depth,depth-board)
    for s=-1,1,2 do
        cheek(k,s)
        wall(k,s)
    end
    record(stack(k,-0.002,0.119,5,-0.6,{{green,0.007,0,0},{0x8f4a3c,0.01,0.003,-0.001},
        {0xcdb98e,0.007,-0.002,-0.002},{0x2f5263,0.011,0.002,-0.001}}))
    stack(k,0.003,0.0642,8.5,0.9,{{0x6e2f3d,0.021,0,-0.005}})
    stack(k,-0.003,0.002,-14,-1,{{0x3c4f63,0.008,0,-0.001}})
    stack(k,0.002,-0.0355,-9,0.4,{{0x466a5f,0.032,0,-0.006}})
    levels(stack(k,0.001,-0.0876,-5.5,0.7,{{0xd8c6a0,0.007,0.002,-0.003},{0x744a5d,0.011,-0.002,-0.001},
        {0x33515c,0.006,0.003,-0.002},{aubergine,0.0092,0,0}}))
end
