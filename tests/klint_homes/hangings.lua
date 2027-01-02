-- Pictures need bare wall behind them, room for a door frame beside them and a free view. Furniture keeps every door free.
local Collision = require("engine.world.collision")
local Game = require("games.linden")
local Objects = require("engine.world.objects")
local Stock = require("games.linden.klint.homes.stock")
local Storeys = require("games.linden.klint.homes.storeys")
local objects = require("engine.world").new(Game.layout).objects
local casing,view = 0.2,0.55

-- The wall line an item hangs on: its span along the wall, its height and the side it faces.
local function hung(level,item)
    local b,box = level.building,Objects.volume(item,item.shape.bounds)
    local x,z = b:locate(box.x,box.z)
    local yaw = item.yaw-b.yaw
    local upright = math.abs(math.sin(yaw))>0.5
    local along,out = upright and z or x,math.floor((upright and math.sin(yaw) or math.cos(yaw))+0.5)
    local low = box.y-b.y
    return {upright=upright,at=upright and x or z,out=out,from=along-box.w/2,to=along+box.w/2,low=low,high=low+box.h,deep=box.d}
end

local function overlaps(p,line,upright,from,to,low,high)
    return (upright or false)==p.upright and math.abs(line-p.at)<0.4 and from<p.to and to>p.from and low<p.high and high>p.low
end

local function crossed(level,p)
    for _,d in ipairs(level.plan.doors) do
        local line,along,half = d.upright and d.x or d.z,d.upright and d.z or d.x,d.width/2+casing
        if overlaps(p,line,d.upright,along-half,along+half,level.y,level.y+(d.height or 2.12)) then return "a door" end
    end
    for _,o in ipairs(level.plan.openings) do
        if overlaps(p,o.line,o.upright,o.at-o.width/2,o.at+o.width/2,o.low,o.high) then return "a window" end
    end
end

-- The back of the frame touches the face of a wall here.
local function backed(level,p,along)
    local back = p.at-p.out*p.deep/2
    for _,e in ipairs(level.plan.walls) do
        if e.kind=="wall" and e.upright==p.upright and along>=e.from and along<=e.to
            and math.abs(back-e.at-(p.out>0 and e.far or e.near))<0.06 then return true end
    end
end

local function covered(level,item,p)
    local b = level.building
    local middle,line = (p.from+p.to)/2,p.at+p.out*view/2
    local x,z = b:point(p.upright and line or middle,p.upright and middle or line)
    local yaw = b.yaw+(p.upright and math.pi/2 or 0)
    local c,s = math.cos(yaw),math.sin(yaw)
    for _,other in ipairs(level.items) do
        local box = Objects.volume(other,other.shape.bounds)
        if other~=item and box.y-b.y<p.high and box.y+box.h-b.y>p.low and (box.x-x)^2+(box.z-z)^2<25 then
            local dx,dz = box.x-x,box.z-z
            local cc,ss = math.abs(math.cos(box.object.yaw-yaw)),math.abs(math.sin(box.object.yaw-yaw))
            if math.abs(dx*c-dz*s)<(p.to-p.from+cc*box.w+ss*box.d)/2-0.01
                and math.abs(dx*s+dz*c)<(view+ss*box.w+cc*box.d)/2-0.01 then return other.shape.id end
        end
    end
end

local function inspect(level,item)
    local p,name = hung(level,item),("%s level %d %s %s"):format(level.building.id,level.number,item.room.kind,item.shape.id)
    local crossing,front = crossed(level,p),covered(level,item,p)
    assert(not crossing,name.." covers "..tostring(crossing))
    assert(not front,name.." hides behind "..tostring(front))
    for i=0,20 do assert(backed(level,p,p.from+(p.to-p.from)*i/20),name.." hangs in the air") end
end

local function solids(level)
    local list,floor = {},level.building.y+level.y
    for _,item in ipairs(level.items) do
        for _,shape in ipairs(item.shape.colliders) do
            local box = Objects.volume(item,shape)
            if box.y+box.h>floor+0.3 and box.y<floor+1.8 then list[#list+1] = box end
        end
    end
    return list
end

-- Somebody walks straight through at one place of the door at least, half a metre on both sides.
local function free(level,boxes,d)
    for i=-4,4 do
        local clear = true
        for k=-5,5 do
            local across,deep = i/4*(d.width/2-Game.radius),k*0.11
            local x,z = level.building:point(d.x+(d.upright and deep or across),d.z+(d.upright and across or deep))
            for _,box in ipairs(boxes) do clear = clear and not Collision.overlaps(box,x,z,Game.radius) end
        end
        if clear then return true end
    end
end

-- Pocket doors of small bathrooms have their own, tighter plan.
local pictures,doors,rooms = 0,0,{}
for _,b in ipairs(Stock.all()) do
    for n=0,b.top do
        local level = Storeys.get(objects,b,n)
        local boxes = solids(level)
        for _,item in ipairs(level.items) do
            if item.shape.id:find("^klint_bild_") then
                inspect(level,item)
                pictures,rooms[b.address.." "..n.." "..item.room.kind] = pictures+1,true
            end
        end
        for _,d in ipairs(level.plan.doors) do
            if d.swing~=0 or d.style~="room" then
                assert(free(level,boxes,d),("%s level %d: furniture before the door at %.1f / %.1f"):format(b.id,n,d.x,d.z))
                doors = doors+1
            end
        end
    end
end
assert(pictures>600,"Only "..pictures.." pictures left")
assert(rooms["15 Net Loft Road 0 living"] and rooms["15 Net Loft Road 1 bed"],"The estate lost its pictures")
print(("Klint homes · %d pictures on bare wall, %d doors without furniture before them"):format(pictures,doors))
