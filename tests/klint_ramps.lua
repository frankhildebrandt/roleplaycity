local Belt = require("games.linden.klint.expressway.belt")
local Feeds = require("games.linden.klint.expressway.feeds")
local Clover = require("games.linden.klint.expressway.clover")
local Lane = require("games.linden.klint.expressway.auxiliary")
local Fleet = require("games.linden.vehicles")
local Drive = require("games.linden.vehicles.drive")
local Chassis = require("games.linden.vehicles.chassis")
local lock = require("tests.steer")

-- Each entrance has its own exit on the opposite side of the same avenue.
local function pairsAtGrade()
    local exits,entries = {},0
    for _,path in ipairs(Feeds.paths) do
        local a,b = path[1],path[#path]
        local top = a.y==0 and b or a
        assert(top.y==9 and Belt.height(top.x,top.z)==9)
        if b.y==0 then exits[b.x+4096*b.z] = true end
    end
    for _,path in ipairs(Feeds.paths) do
        local a = path[1]
        if a.y==0 then
            local x,z = a.x+2*Lane.ramp*a.dx,a.z+2*Lane.ramp*a.dz
            local key = x+4096*z
            assert(exits[key],("No paired exit for %g, %g"):format(a.x,a.z))
            exits[key],entries = nil,entries+1
        end
    end
    assert(entries==6 and not next(exits))
end

-- Keep the vehicle in the auxiliary lane first, then change into the outer through lane.
local function merge(path,entry)
    local join = path[entry and #path or 1]
    local result = {}
    local function point(i)
        local f = math.max(0,math.min(1,(i-26)/40))
        local offset = Lane.centre-5.7*f*f*(3-2*f)
        local x,z
        if join.z<11700 then
            x,z = join.x+(entry and -i or i),11688-offset
        elseif join.z>12100 then
            x,z = join.x-i,12168+(entry and -offset or offset)
        else
            local cx = join.x<408 and -168 or 984
            local s = join.x<cx and -1 or 1
            x,z = cx+s*offset,join.z+(entry and -s or s)*i
        end
        assert(Belt.height(x,z)==9,"Missing merge deck")
        result[#result+1] = {x=x,y=9,z=z,speed=math.min(13,4+i/5)}
    end
    if not entry then for i=72,2,-2 do point(i) end end
    for _,p in ipairs(path) do result[#result+1] = p end
    if entry then for i=2,72,2 do point(i) end end
    return result
end

-- Join the street lane two metres from its centre with a nine-metre right turn.
local function street(path)
    local entry = path[1].y==0
    local a,b = path[entry and 1 or #path],path[entry and 2 or #path-1]
    if a.y~=0 then return path end
    local result = {}
    local function turn(i)
        local angle = math.min(i,18)*math.pi/36
        local along = 1+9*math.sin(angle)
        local side = 9*(1-math.cos(angle))+math.max(0,i-18)
        local x = a.x+(a.x-b.x)*along/2-a.dx*side
        local z = a.z+(a.z-b.z)*along/2-a.dz*side
        result[#result+1] = {x=x,y=0.03,z=z}
    end
    if entry then for i=26,0,-1 do turn(i) end end
    for _,p in ipairs(path) do result[#result+1]=p end
    if not entry then for i=0,26 do turn(i) end end
    return merge(result,entry)
end

local function distance(p,x,z)
    return math.sqrt((p.x-x)^2+(p.z-z)^2)
end

-- Start on the approach and continue until the rear axle has cleared the ramp.
local function extend(a,b,d)
    local angle = math.atan2(a.x-b.x,a.z-b.z)
    return {x=a.x+d*math.sin(angle),y=a.y,z=a.z+d*math.cos(angle)}
end

-- Steer the rear axle along the ramp with the whole parked fleet present.
local function run(world,path,kind)
    local fleet = Fleet.new(world)
    local a,b = path[1],path[2]
    local car = fleet:add(#fleet.list+1,kind,extend(a,b,6),math.atan2(a.x-b.x,a.z-b.z))
    local finish = extend(path[#path],path[#path-1],10)
    local i = 1
    for tick = 1,4000 do
        while i<#path and distance(path[i+1],car.x,car.z)<distance(path[i],car.x,car.z) do i=i+1 end
        if i==#path and distance(finish,car.x,car.z)<6 then return end
        local speed = path[i].speed or (car.y<1 and 3 or 4)
        local lookahead = car.y<1 and 3.5 or 5
        local j = i
        while j<=#path and distance(path[j],car.x,car.z)<lookahead do j=j+1 end
        local goal = path[j] or finish
        local x,z = Chassis.point(car,0,car.spec.axle)
        local bearing = math.atan2(x-goal.x,z-goal.z)
        local angle = math.atan(4*car.spec.axle*math.sin(car.yaw-bearing)/distance(goal,x,z))
        local steer = math.max(-1,math.min(1,angle/lock(car)))
        Drive.step(fleet,car,{right=steer,forward=car.speed<speed and 1 or car.speed>speed+0.3 and -1 or 0},1/60)
        if car.speed<=0 or math.abs(car.y-path[i].y)>0.6 then
            error(("%s blocked or off ramp at %.2f, %.2f"):format(car.spec.name,car.x,car.z))
        end
    end
    error("Ramp timeout")
end

return function(world)
    pairsAtGrade()
    for _,paths in ipairs({Feeds.paths,Clover.paths}) do
        for _,path in ipairs(paths) do
            local route = street(path)
            run(world,route,8)
            run(world,route,9)
        end
    end
    print("Klint · 6 paired junctions and 4 connecting ramps by truck and bus")
end
