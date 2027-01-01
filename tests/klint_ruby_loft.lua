if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Clubs = require("games.linden.klint.clubs")
local Ceiling = require("games.linden.klint.clubs.ruby.ceiling")
local Crew = require("games.linden.klint.clubs.crew")
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Loft = require("games.linden.klint.clubs.ruby.loft")
local Motion = require("games.linden.doors.motion")
local Plan = require("games.linden.klint.clubs.ruby.plan")
local o = Clubs.sites["7 East Cut Avenue"].origin
local grid = 0.15

-- Walk the way a player does and change floors on the stairs.
local function walker(world)
    local guest = Game.spawn(1,"Nora")
    return guest,function(x,z)
        local n = math.ceil(math.max(math.abs(o.x+x-guest.x),math.abs(o.z+z-guest.z))/0.1)
        for i=n,1,-1 do
            local previousX,previousZ = guest.x,guest.z
            Levels.view(world,guest.state.floor):move(guest,(o.x+x-guest.x)/i,(o.z+z-guest.z)/i,Game.radius)
            Levels.advance(world,guest,previousZ,previousX)
        end
        assert(math.abs(guest.x-o.x-x)+math.abs(guest.z-o.z-z)<0.001,
            ("Ruby loft · stopped at %.2f / %.2f towards %g / %g"):format(guest.x-o.x,guest.z-o.z,x,z))
    end
end

-- Climb both lanes, visit the gallery and the lounge, then leave the same way.
local function climb(world)
    local guest,walk = walker(world)
    guest.x,guest.z = o.x+1.6,o.z-0.85
    local lane = {{1.6,-0.85},{6.2,-0.85},{6.2,-2.05},{1.8,-2.05}}
    local way = {{1.8,-3.7},{-4.6,-3.7},{1.8,-3.7},{4.5,-3.7},{4.5,-13.4}}
    for i,v in ipairs(lane) do
        walk(unpack(v))
        local level = guest.state.floor or 0
        assert(level==(i==4 and 1 or 0),"Ruby loft · wrong floor on the way up")
        local height = Levels.view(world,level):height(guest.x,guest.z)
        assert(math.abs(height-({0,Loft.y/2,Loft.y/2,Loft.y})[i])<0.001,"Ruby loft · height of the stairs")
    end
    for _,v in ipairs(way) do walk(unpack(v)) end
    for i=#way,1,-1 do walk(unpack(way[i])) end
    for i=4,1,-1 do walk(unpack(lane[i])) end
    assert(guest.state.floor==0,"Ruby loft · nobody gets down again")
end

-- The lower ceiling stays clear of the stairs.
local function stairwell()
    local stair = Loft.stair
    local k = setmetatable({detail=1},{__index=function() return function() end end})
    function k:box(x,y,z,w,h,d)
        local beside = x-w/2>=stair.turn or x+w/2<=stair.x or z-d/2>=stair.first[1] or z+d/2<=stair.second[2]
        assert(beside or y-h/2>Loft.y+2.2,"Ruby loft · the ceiling closes the stairs")
    end
    Ceiling.draw(k)
end

-- Fill the floor from the lobby. Only the staff doors lead behind the bar and into the booth.
local function reach(world,x,z)
    local queue,seen = {{0,-7}},{}
    for _,point in ipairs(queue) do
        for _,step in ipairs({{1,0},{-1,0},{0,1},{0,-1}}) do
            local i,j = point[1]+step[1],point[2]+step[2]
            local u,v,key = i*grid,j*grid,i*1000+j
            if not seen[key] and v< -0.5 and v> -14 and math.abs(u)<6.7 and not world:blocked(o.x+u,o.z+v,Game.radius) then
                if (u-x)^2+(v-z)^2<0.3^2 then return true end
                seen[key],queue[#queue+1] = true,{i,j}
            end
        end
    end
end

local function staff(world)
    local doors = {}
    local function turn(door,open)
        world.open[door.id] = open
        Motion.advance(world,door)
    end
    for _,door in ipairs(world.objects.slidingDoors) do
        if door.object.shape.id=="rubyrooms_personaltuer" then doors[#doors+1] = door end
    end
    assert(#doors==2,"Ruby Rooms needs two staff doors")
    for _,door in ipairs(doors) do turn(door) end
    for _,post in ipairs({{"bar",-5.5,-3.2,doors[1]},{"booth",4.4,-4.55,doors[2]}}) do
        local name,x,z,door = unpack(post)
        assert(not reach(world,x,z),"Guests walk into the "..name)
        turn(door,true)
        assert(reach(world,x,z),"Staff cannot reach the "..name)
        turn(door)
    end
end

-- Follow a look and start behind the glass or the rail, if it passes one. The floor must not be in its way.
local function sees(world,eye,x,y,z,line)
    local from,to = {x=o.x+eye[1],y=eye[2],z=o.z+eye[3]},{x=o.x+x,y=y,z=o.z+z}
    if line then
        local t = line.axis=="x" and (line.at-eye[1])/(x-eye[1]) or (line.at-eye[3])/(z-eye[3])
        for _,axis in ipairs({"x","y","z"}) do from[axis] = from[axis]+(to[axis]-from[axis])*t end
        assert(from.y>Loft.y+0.02,"Ruby loft · the floor hides the show")
    end
    return world:trace(from,to)==1
end

-- Show the upper body of a performer on the stage and at the tip of the runway.
local function views(world)
    local marks = {{-1.6,1.6,-15.6},{0.2,1.6,-15.6},{Plan.runway.x-0.45,1.6,Plan.runway.z-1}}
    local milo,counter = Crew.rubyrooms,0
    for _,item in ipairs(world.objects.all) do
        local x,z = item.x-o.x,item.z-o.z
        if item.shape.id=="kneipe_barhocker" and math.abs(x+3.16)<0.01 and z> -5 and z<0 then
            counter = counter+1
            for _,m in ipairs(marks) do assert(sees(world,{x,1.27,z},unpack(m)),"The bar hides the stage") end
        end
    end
    assert(counter==3)
    for i=1,2 do assert(sees(world,{milo.x,1.62,milo.z-0.25},unpack(marks[i])),"Milo cannot see the stage") end
    local rail,pane = {axis="x",at=Loft.void-0.06},{axis="z",at=Loft.edge-0.06}
    for i,b in ipairs(Loft.benches) do
        local line = b[3]==-90 and i<=3 and rail or b[3]==180 and b[2]< -5 and pane
        for s=-0.43,0.43,0.86 do
            if line==rail then assert(sees(world,{b[1],Loft.y+1.27,b[2]+s},marks[1][1],1.6,-15,line),"Gallery view "..i) end
            if line==pane then for m=1,2 do assert(sees(world,{b[1]+s,Loft.y+1.27,b[2]},marks[m][1],1.6,-15.6,line),"Lounge view "..i) end end
        end
    end
end

-- Sit down on every place upstairs and get up again on the same floor.
local function seating(world)
    local upper,count = Levels.view(world,1),0
    for _,seat in ipairs(upper.grid:at(o.x,o.z-5).seats) do
        if math.abs(seat.x-o.x)<7 and seat.z<o.z and seat.z>o.z+Loft.back then
            local guest,sat = Game.spawn(1,"Sam"),false
            guest.state.floor = 1
            for turn=0,23 do
                for far=0.7,1.3,0.2 do
                    local a = turn*math.pi/12
                    guest.x,guest.z = seat.x+far*math.sin(a),seat.z+far*math.cos(a)
                    if not sat and Levels.supports(world.objects,1,guest.x,guest.z) and not upper:blocked(guest.x,guest.z,Game.radius) then
                        local action,found = Game.interaction(world,guest,{guest})
                        if action=="sit" and found==seat then
                            assert(Game.action(world,guest,{guest},"use") and guest.state.sitting)
                            assert(Game.action(world,guest,{guest},"use") and not guest.state.sitting and guest.state.floor==1)
                            sat = true
                        end
                    end
                end
            end
            assert(sat,("Seat %.2f / %.2f is out of reach"):format(seat.x-o.x,seat.z-o.z))
            count = count+1
        end
    end
    assert(count==2*#Loft.benches,"Ruby loft · "..count.." seats")
    return count
end

-- The pane closes the lounge, the rail keeps everybody on the gallery.
local function edges(world)
    local upper = Levels.view(world,1)
    for x=-6.6,2.4,0.3 do assert(upper:blocked(o.x+x,o.z+Loft.edge+0.1,Game.radius),"Gap in the front") end
    for z=-6.4,-13.6,-0.3 do assert(upper:blocked(o.x+Loft.void+0.1,o.z+z,Game.radius),"Gap in the rail") end
    assert(Clubs.height(1,o.x-0.7,o.z-9)==nil and Clubs.height(1,o.x+5,o.z-9)==Loft.y and not Clubs.height(2,o.x+5,o.z-9))
end

local function check(world)
    climb(world)
    stairwell()
    staff(world)
    views(world)
    edges(world)
    print(("Ruby Rooms · stairs, gallery and lounge with %d seats, clear views of the stage and two staff doors"):format(seating(world)))
end

if ... then return check end
check(require("engine.world").new(Game.layout))
