local Width = require("games.linden.klint.expressway.width")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.klint.expressway.retaining.paint")
local Wash = require("games.linden.klint.expressway.retaining.wash")
local mackerel = require("games.linden.klint.expressway.retaining.mackerel")
local concrete,tint = Paint.wall,Paint.tint
local half = Width.half-0.03

-- Adjacent pours share the exact same wet edge, even across a tile boundary.
local function foot(key,top)
    local rise = 0.21+((key*key+7*key)%37)*0.012
    local tone = M.concrete+0x292c25+(key%13)*0x010101
    return math.min(rise,top*0.68),tone
end

-- Paint the lower course into the wall itself. Leave the sheltered backs dry.
local function panel(k,l,r,h,t,leftKey,rightKey)
    local y,v = -0.26,-0.26
    if leftKey then
        local u,dark = foot(leftKey,h)
        local w,wet = foot(rightKey,t)
        local base = M.concrete+0x53544a
        k:tri(l,y,0, r,v,0, r,w,0,tint(k,base,dark,wet,concrete))
        k:tri(l,y,0, r,w,0, l,u,0,tint(k,base,dark,concrete,concrete))
        y,v = u,w
    end
    k:tri(l,y,0, r,v,0, r,t,0,concrete)
    k:tri(l,y,0, r,t,0, l,h,0,concrete)
end

-- Join up to three straight spans inside one tile. The wharf stores one bank
-- in reverse order. Both directions keep the same wet edge at the tile boundary.
local function pour(list,i,a,b)
    for j=i+1,i+2 do
        local p = list[j]
        if not p or not p.bank or math.min(p.a.y,p.b.y)<1 then break end
        if p.a==b then b=p.b
        elseif p.b==a then a=p.a
        else break end
        i = j
    end
    return a,b,i
end

-- Paving runs up to some of these walls and may end right at a joint. Take the higher side.
local function pavement(x,z,turned)
    local lift = require("games.linden.klint.sidewalk").lift
    if turned then return math.max(lift(-z-0.1,x),lift(-z+0.1,x)) end
    return math.max(lift(x,z-0.1),lift(x,z+0.1))
end

-- The old cap box shared its last ten centimetres with both side faces.
-- Carry the two sides to the outside of the cap and close just the open end.
return function(k,list,i)
    local p = list[i]
    local a,b = p.a,p.b
    if math.min(a.y,b.y)<1 then return i end
    if k.detail>=2 then a,b,i=pour(list,i,a,b) end
    local street = a.z==b.z and a.dz or a.dx
    local turned = a.z==b.z
    if turned then
        k = k:at(0,0,0,-90)
        a,b = {x=a.z,y=a.y,z=-a.x},{x=b.z,y=b.y,z=-b.x}
    end
    if a.z>b.z then a,b=b,a end
    local high = a.y>b.y and a or b
    local cap = (high.y==9 or high.z==11648) and high
    for s=-1,1,2 do
        local left,right = a,b
        if s>0 then left,right=b,a end
        local face = k:at(a.x+s*half,0,right.z,s*90)
        local l = a.z-b.z-(cap==left and 0.1 or 0)
        local r = cap==right and 0.1 or 0
        local seed = a.x*19
        panel(face,l,r,left.y-0.94,right.y-0.94,s==street and seed+left.z,seed+right.z)
        local ground = k.detail<2 and pavement(a.x+s*(half+0.05),right.z,turned)
        if k.detail<2 and p.reflect then
            Wash.joint(face,right.y-Width.web(p.a),a.x,right.z,s==street,ground)
        end
        if a.x==1001 and right.z==11862 and s==street then
            mackerel(face)
            if k.detail==0 then Wash.pour(face,ground) end
        end
    end
    if cap then
        local dir = high==a and -1 or 1
        local endWall = k:at(high.x,0,high.z+0.1*dir,dir==1 and 0 or 180)
        local seed = high.x*19+high.z
        panel(endWall,-half,half,high.y-0.86,high.y-0.86,seed,seed)
        if k.detail<2 and high.x==1001 and high.z==11868 then
            Wash.cap(endWall:at(-half,0,0),high.y-Width.web(p.a),pavement(high.x-half,high.z+0.15*dir,turned))
        end
    end
    return i
end
