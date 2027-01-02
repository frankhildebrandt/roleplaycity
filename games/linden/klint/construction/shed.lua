local Frame = require("games.linden.scenery.city.frame")
local M = require("games.linden.scenery.materials")
local Paint = require("games.linden.scenery.traces.paint")
local Plan = require("games.linden.klint.plan")
local Routes = require("games.linden.klint.transit.routes")
local Walk = require("games.linden.klint.sidewalk")
local Profile = require("games.linden.klint.lanes.profile")
local Shed = {clearance=2.72}
local abs = math.abs
local pipe, beam, sheet = M.iron+0x6d736f, M.iron+0x7c3329, M.iron+0x858a86
local parapet, timber = M.iron+0x2f5044, M.planks+0x80623f
local front, back, pitch = Profile.road+0.62, Profile.wall-0.42, 2.6
local deep, middle = back-front, (front+back)/2
local top = 3.02
local horizon = {x=0,z=0}

-- The sidewalk shed ends before the corner and the kerb drop of the crossing.
local function extent(cell,b)
    local a,c = b.x-b.w/2+0.4,b.x+b.w/2-0.4
    local corner = cell.x+cell.sx*(24-Profile.past-0.8)
    if cell.sx>0 then return a,math.min(c,corner) end
    return math.max(a,corner),c
end

local function free(x,z,cell,w)
    for _,list in ipairs({Plan.stops,Routes.points}) do
        for _,p in ipairs(list) do
            if abs(x-p.x)<w/2+4 and abs(z-p.z)<6 then return false end
        end
    end
    return Walk.lift(x-w/2,z)>0 and Walk.lift(x+w/2,z)>0
end

-- Posts collide one by one, and the deck above them keeps tree crowns away.
function Shed.populate(cell,b)
    local a,c = extent(cell,b)
    local n = math.floor((c-a)/pitch)
    local p = {x=(a+c)/2,y=0,z=cell.z+cell.sz*(24-middle),w=n*pitch,bays=n,seed=b.seed,yaw=cell.sz==1 and 0 or math.pi}
    if n<3 or not free(p.x,cell.z+cell.sz*(24-front),cell,p.w) then return end
    for i = 0,n do
        for s = -1,1,2 do
            cell.solids[#cell.solids+1] = {x=p.x+(i-n/2)*pitch,y=0,z=p.z+s*deep/2,w=0.14,d=0.14,h=Shed.clearance,volume=true}
        end
    end
    cell.solids[#cell.solids+1] = {x=p.x,y=Shed.clearance,z=p.z,w=p.w+0.5,d=deep+0.5,h=1.5,volume=true}
    cell.shed = p
end

-- A height of the pavement below each row of posts, both planks lie level on it.
local function post(k,x,z,y)
    k:box(x,y+0.025,z,0.36,0.05,0.3,timber)
    k:post(x,y+0.05,z,0.048,Shed.clearance-y-0.05,pipe,nil,k.detail==0 and 8 or 5)
    if k.detail>0 then return end
    k:box(x,y+0.058,z,0.17,0.016,0.17,pipe)
    k:post(x,y+0.33,z,0.058,0.07,pipe,nil,8)
end

local function braces(k,p)
    local z = deep/2
    for i = 0,p.bays-1 do
        local x = (i-p.bays/2)*pitch
        k:rod(x,2.05,-z,x+0.72,Shed.clearance,-z,0.03,pipe,5)
        k:rod(x+pitch,2.05,-z,x+pitch-0.72,Shed.clearance,-z,0.03,pipe,5)
    end
    k:rod(-p.w/2,1.02,-z,p.w/2,1.02,-z,0.03,pipe,5)
end

-- Every second bay carries a caged bulb under the joists.
function Shed.bulbs(p)
    local list = {}
    for i = 1,p.bays,2 do list[#list+1] = (i-0.5-p.bays/2)*pitch end
    return list
end

local function roof(k,p)
    k:box(0,top-0.045,0,p.w+0.34,0.05,deep+0.34,sheet)
    for s = -1,1,2 do k:box(0,2.82,s*deep/2,p.w+0.3,0.2,0.1,beam) end
    for s = -1,1,2 do
        k:box(0,top+0.56,s*(deep/2+0.14),p.w+0.34,1.14,0.05,parapet)
        k:box(s*(p.w/2+0.14),top+0.56,0,0.05,1.14,deep+0.28,parapet)
    end
    if k.detail>1 then return end
    for i = 0,p.bays*2 do k:box((i/2-p.bays/2)*pitch,2.88,0,0.07,0.15,deep,pipe) end
    for i = 1,p.bays-1 do
        for s = -1,1,2 do k:box((i-p.bays/2)*pitch,top+0.56,s*(deep/2+0.175),0.05,1.14,0.02,beam) end
    end
end

-- The closed parapet stays in the skyline when the posts are no longer visible.
function Shed.draw(g,cell,detail)
    local p = cell.shed
    if not p then return end
    local k = Frame.new(g,detail==3 and horizon or cell,p,detail)
    if detail==3 then return k:box(0,top+0.5,0,p.w+0.34,1.26,deep+0.34,parapet) end
    roof(k,p)
    local low,high = 0.15,Walk.slope(back)
    for i = 0,p.bays do
        local x = (i-p.bays/2)*pitch
        post(k,x,deep/2,low)
        post(k,x,-deep/2,high)
    end
    for _,x in ipairs(Shed.bulbs(p)) do k:oval(x,2.68,0,0.07,0.09,0.07,detail==0 and 8 or 4,0x18ffe2b4) end
    if detail>1 then return end
    braces(k,p)
    if detail>0 then return end
    k:cord(0.012,0x242625,{-p.w/2,2.8,0.05,0,2.76,0.05,p.w/2,2.8,0.05})
    for i = 1,3 do
        Paint.face(k:at((i-2)*p.w*0.31,top+0.5,deep/2+0.168),0,0,0,0.86,0.58,({0xb4a98f,0x8d9c96,0xa5815e})[(p.seed+i)%3+1],(p.seed+i*3)%5-2)
    end
end

function Shed.lights(renderer,cell,power)
    local p = cell.shed
    if not p or power<=0 then return end
    for i,x in ipairs(Shed.bulbs(p)) do
        if i%2==1 then renderer:light(p.x+x*math.cos(p.yaw),2.55,p.z,6.5,0xffd9a0,power*0.85,true) end
    end
end

return Shed
