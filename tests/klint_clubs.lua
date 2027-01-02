if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Clubs = require("games.linden.klint.clubs")
local Nightlife = require("games.linden.klint.nightlife")
local Plan = require("games.linden.klint.plan")
local DJs = require("games.linden.klint.clubs.djs")
local Look = require("games.linden.character.look")
local M = require("games.linden.scenery.materials")
local Profile = require("games.linden.klint.lanes.profile")
local Shell = require("games.linden.klint.clubs.shell")
local Outlook = require("games.linden.klint.clubs.outlook")
local Ruby = require("games.linden.klint.clubs.ruby.plan")
local Loft = require("games.linden.klint.clubs.ruby.loft")

-- The entrance and service paths join the main aisle of each club. The lobby of Ruby Rooms turns twice.
local clubs = {
    rubyrooms={aisle=2,seats=43,lamps=28,entrance={{0,-1.5},{-0.92,-1.9},{-0.92,-3.42},{1.6,-3.42},{1.6,-5.5}},
        service={{1.85,-13.5},{3.6,-13.5},{3.6,-24.4},{0,-24.4}}},
    aftercut={aisle=0,seats=12,lamps=10,entrance={},service={}},
    velvetfinch={aisle=0,seats=17,lamps=8,entrance={},service={}},
}

-- Each route starts in the main aisle. Walk the same way back from behind the bar or decks.
local routes = {
    rubyrooms={
        {{-2.2,-5.5},{-2.2,-3.2,"kneipe_barhocker"}},
        {{-2.2,-5.5},{-2.2,-6.1},{-5.5,-6.1,"rubyrooms_personaltuer","open"},{-5.5,-3.2}},
        {{1.6,-5.5},{1.6,-3.42,"rubyrooms_personaltuer","open"},{3.45,-3.42},{3.45,-4.55},{5.4,-4.55}}, {{-3.6,-13.5},{-3.6,-6}},
        {{3.6,-13.5},{3.6,-20.4},{5.3,-20.4}},
        solid={{-4.12,-3.2},{4.85,-5.43},{2.85,-8.55},{-6.57,-11.85},{Ruby.runway.x,Ruby.runway.z},
            {2.2,-2.06},{5.6,-3.72},{-5.5,-5.31},{2.3,-3.42},{5.65,-16.42},{-1.43,-18.86}},
    },
    aftercut={
        {{-2.72,-3,"kneipe_barhocker"}}, {{-5.74,-1.2},{-5.74,-4.8}},
        {{3.45,-10}}, {{5.95,-5},{5.95,-10}}, {{-2.9,-10},{-2.9,-12.8},{2.9,-12.8}},
        solid={{-4.6,-4.8},{4.8,-10},{4.2,-7.3},{4.2,-12.7}},
    },
    velvetfinch={
        {{2.3,-2.3,"ironhook_armchair_chestnut"}}, {{-4.05,-12.88,"kneipe_barhocker"}},
        {{-4.05,-16.1}}, {{3.36,-9}}, {{5.6,-11.5},{5.6,-9}},
        solid={{-4.05,-14.8},{-4.05,-17.63},{4.4,-9}},
    },
}

-- Draw the shell in every pass. Only the two interior meshes include the rain-sensitive threshold.
local function geometry(world,cell,door)
    local count,wet,smoothed,interior
    local reserve,sight = require("tests.klint_club_jambs")(world,cell,door)
    local function clear(...)
        if interior then reserve(...) end
    end
    local function draw() count=count+1 end
    local function size() return count end
    local function still() end
    local mesh = {hem=draw,flag=draw,wallUV=draw,joint=draw,plant=still,still=still,vertexCount=size,triangles=size}
    function mesh:box(u,y,v,w,h,d,color,yaw)
        draw()
        local c,s = math.abs(math.cos(yaw or 0)),math.abs(math.sin(yaw or 0))
        local a,b = (w*c+d*s)/2,(w*s+d*c)/2
        clear(u-a,y-h/2,v-b,u+a,y+h/2,v+b,(yaw or 0)==0 and color)
    end
    function mesh:oval(u,y,v,a,b,c)
        draw()
        clear(u-a,y-b,v-c,u+a,y+b,v+c)
    end
    function mesh:tube(u,y,v,a,b,c,r,tip)
        draw()
        local m = math.max(r,tip)
        clear(math.min(u,a)-m,math.min(y,b)-m,math.min(v,c)-m,
              math.max(u,a)+m,math.max(y,b)+m,math.max(v,c)+m)
    end
    function mesh:triangle(u,y,v,a,b,c,d,e,f,color)
        draw()
        clear(math.min(u,a,d),math.min(y,b,e),math.min(v,c,f),
              math.max(u,a,d),math.max(y,b,e),math.max(v,c,f))
        if color==M.flags+cell.clubHouse.club.brand.color then wet=true end
    end
    function mesh:smooth() smoothed=true end
    local last = math.huge
    for detail=0,3 do
        count,wet,smoothed,interior = 0,false,false,detail<2
        Clubs.draw(mesh,cell,detail)
        Nightlife.draw(mesh,cell,detail)
        if interior then sight(detail) end
        assert(wet==interior and smoothed==(detail==0))
        assert(count>0 and (count<last or detail==3 and count==last))
        last = count
    end
end

-- Verify the two sides of Ruby Alley and the change from room lights to street neon at dusk.
local function frontage(cell,p)
    local names,lights = {},{}
    local font = {width=function(_,text) return #text end}
    function font:sign(name)
        names[name] = (names[name] or 0)+1
    end
    local fonts = {bold=font,serif=font}
    Clubs.label(fonts,cell)
    Nightlife.label(fonts,cell)
    assert(names[p.name]==1 and names.WC==1,p.name)
    if p.id=="rubyrooms" then assert(names["Harlan Peep Show"]==1) end
    for power=0,1 do
        local outside,inside = 0,0
        function lights:light(x,y,z,r,color,level,open)
            assert(r>0 and level>0)
            if z<p.origin.z and z>p.origin.z-Shell.back(p) then
                assert(not open,p.name.." indoor lamp")
                inside=inside+1
            else
                assert(open,p.name.." exterior lamp")
                if z>p.origin.z and color==p.light then outside=outside+1 end
            end
        end
        Clubs.lights(lights,cell,power)
        Nightlife.lights(lights,cell,power)
        assert(inside==clubs[p.id].lamps and outside==power*(p.id=="rubyrooms" and 2 or 1),p.name)
    end
end

-- Leave room for guests already at the tables to stand up again.
local function roomToStand(players,player)
    for _,guest in ipairs(players) do
        local spot = guest.standing
        if (spot.x-player.x)^2+(spot.z-player.z)^2<(2*Game.radius)^2 then return false end
    end
    return true
end

-- Fill every seat from the connected part of the floor, including both ends of each sofa.
local function seating(world,p)
    local o = p.origin
    local player = Game.spawn(1,"Sam")
    local players,queue,seen,seated = {},{},{},{}
    local ruby,rear = p.id=="rubyrooms",0.7-Shell.seam(p)
    local focus = {x=o.x-(ruby and 0.7 or 0),y=1.72,z=o.z-(ruby and 10.5 or 9.5)}
    -- Walk on a grid of twenty centimetres.
    local function step(i,j)
        local x,z = i/5,j/5
        if math.abs(x)>6.5 or z<rear or z> -0.5 then return end
        local key = 1000*j+i
        if seen[key] then return end
        seen[key] = true
        if not world:blocked(o.x+x,o.z+z,Game.radius) then queue[#queue+1]={i,j} end
    end
    step(0,-5)
    for _,point in ipairs(queue) do
        local i,j = unpack(point)
        player.x,player.z = o.x+i/5,o.z+j/5
        local action,seat = Game.interaction(world,player,players)
        if action=="sit" and roomToStand(players,player) then
            assert(not seated[seat] and (ruby or seat.object))
            players[#players+1] = player
            assert(Game.action(world,player,players,"use") and player.state.sitting)
            assert(player.x==seat.x and player.z==seat.z and Game.location(world,player)==p.name)
            -- Only the cabins and the dressing room are private.
            local private = ruby and seat.z<o.z-14
            local eye = {x=player.x,y=1.27,z=player.z}
            assert((world:trace(eye,focus)<1)==private,p.name.." sightline")
            seated[seat] = true
            player = Game.spawn(#players+1,"Guest")
        end
        step(i-1,j)
        step(i+1,j)
        step(i,j-1)
        step(i,j+1)
    end
    assert(#players==clubs[p.id].seats,p.name.." reachable seats "..#players)
    for _,guest in ipairs(players) do
        assert(Game.action(world,guest,players,"use") and not guest.state.sitting)
        assert(not world:blocked(guest.x,guest.z,Game.radius))
    end
end

-- A server-sized crowd must stay on the pavement, even beside the Crown Street shelter.
local function arrivals(world,p)
    local visitors = {}
    for id=1,Game.capacity do
        local guest = Game.spawn(id,"Guest")
        guest.x,guest.z = Plan.stops[1].x,Plan.stops[1].z
        assert(Game.action(world,guest,visitors,"travel:"..p.id),p.name.." arrival "..id)
        local z = guest.z-p.origin.z
        assert(z>Game.radius and z+Game.radius<Profile.wall-Profile.road,p.name)
        if id<=16 then assert(Game.location(world,guest)==p.name) end
        visitors[id] = guest
    end
end

local function visit(world,p)
    local player,o = Game.spawn(1,"Nora"),p.origin
    local players = {player}
    player.x,player.z = Plan.stops[1].x,Plan.stops[1].z
    assert(Game.action(world,player,players,"travel:"..p.id))
    local cell = world.grid:at(player.x,player.z)
    assert(cell.clubHouse.club==p and cell.clubHouse.rebuilt and Game.location(world,player)==p.name,p.name)
    local door = assert(world:nearDoor({x=o.x,z=o.z,state={}},Game.reach))
    assert(door.id==o.door and door.y==0.029 and door.z==o.z-0.35,p.name)
    geometry(world,cell,door)
    frontage(cell,p)
    seating(world,p)
    local function blocked(x,z)
        return world:blocked(o.x+x,o.z+z,Game.radius)
    end
    local function walk(x,z)
        world:move(player,o.x+x-player.x,o.z+z-player.z,Game.radius)
        assert(math.abs(player.x-o.x-x)+math.abs(player.z-o.z-z)<0.001,
            ("%s stopped at %.2f / %.2f on the way to %g / %g"):format(p.name,player.x-o.x,player.z-o.z,x,z))
    end
    local function cross(s)
        player.move = {x=0,z=s}
        Game.updateDoors(world,players,0.5,Game.radius)
        assert(world.open[o.door] and not blocked(0,-0.35),p.name)
        player.move = nil
        walk(0,1.9*s)
        Game.updateDoors(world,players,3,Game.radius)
        assert(blocked(0,-0.35),p.name)
    end
    local function use(verb,id)
        local action,item = Game.interaction(world,player,players)
        assert(action==verb and item.object.shape.id==id,p.name.." "..verb.." "..id)
        assert(Game.action(world,player,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        if verb=="sit" then
            assert(player.state.sitting and Game.action(world,player,players,"use") and not player.state.sitting)
        else
            assert(world:blocked(item.x,item.z,Game.radius)==(verb=="close"))
        end
    end
    assert(blocked(0,-0.35) and not blocked(0,0.17),p.name)
    assert(blocked(-4,0) and blocked(4,0) and blocked(0,-Shell.back(p)),p.name)
    for _,v in ipairs(routes[p.id].solid) do assert(blocked(unpack(v)),p.name.." missing obstacle "..v[1]) end
    local plan = clubs[p.id]
    local function follow(path)
        for _,v in ipairs(path) do walk(unpack(v)) end
    end
    local function back(path)
        for i=#path,1,-1 do walk(unpack(path[i])) end
    end
    walk(0,0.6)
    cross(-1)
    follow(plan.entrance)
    for _,route in ipairs(routes[p.id]) do
        walk(plan.aisle,route[1][2])
        for _,v in ipairs(route) do
            walk(v[1],v[2])
            assert(Game.location(world,player)==p.name)
            if v[3] then use(v[4] or "sit",v[3]) end
        end
        back(route)
        walk(plan.aisle,route[1][2])
    end
    -- Close and reopen each service door from inside the room.
    local z = -1.84-Shell.seam(p)
    follow(plan.service)
    walk(0,z)
    for s=-1,1,2 do
        local door = p.id..(s<0 and "_buerotuer" or "_wctuer")
        walk(s*0.67,z)
        use("open",door)
        walk(s*2.11,z)
        use("close",door)
        if s<0 then
            walk(-3.55,z)
            use("sit","polizei_drehstuhl")
        else
            walk(2.72,z)
            walk(2.72,z-1.3)
            use("sit","polizei_wc")
            walk(2.72,z)
        end
        walk(s*2.11,z)
        use("open",door)
        walk(s*0.67,z)
        use("close",door)
        walk(0,z)
    end
    back(plan.service)
    walk(plan.aisle,-5.5)
    back(plan.entrance)
    walk(0,-0.87)
    cross(1)
    if p.id=="rubyrooms" then
        assert(world:height(o.x-0.7,o.z-9)==Ruby.stage.y and world:height(o.x-2.6,o.z-9)==0)
        walk(10,1.9)
        walk(10,-32)
        walk(0,-32)
        walk(0,-31)
        assert(blocked(0,-30.18))
    end
end

-- Only an eye inside sees the town from the facade. Tiles whose centre lies 55 m behind it are left out, and those
-- begin behind the back wall.
local function enclosed(world,p)
    local o,back = p.origin,Shell.back(p)
    local function from(x,y,z) return Outlook.from({x=o.x+x,y=y,z=o.z+z}) end
    for _,z in ipairs({-0.1,-3,-back/2,-back+0.1}) do
        local view = from(0,1.62,z)
        if p.id=="rubyrooms" and z<-Outlook.depth then assert(view.reach==1,p.name)
        else assert(view.eye==o and view.yaw==math.pi and not view.reach,p.name) end
    end
    assert(not (from(0,1.62,0.1) or from(0,1.62,-back-0.1) or from(7.1,1.62,-3) or from(0,8,-3) or from(0,-1.62,-3)),p.name)
    assert(back<55-world.grid.size/2,p.name)
end

-- With every door open, no straight line leads from either floor at the outlook depth of Ruby Rooms to its entrance.
-- Lines from farther back pass the same depth first.
local function secluded()
    local walls = {}
    local function add(x,z,w,d,h,y) walls[#walls+1] = {x-w/2,x+w/2,y,y+h,z-d/2,z+d/2} end
    for _,w in ipairs(Ruby.walls) do add(unpack(w)) end
    for _,w in ipairs(Loft.walls) do add(unpack(w)) end
    for _,f in ipairs(Loft.floors) do add((f[1]+f[2])/2,(f[3]+f[4])/2,f[2]-f[1],f[4]-f[3],Loft.y-Loft.under,Loft.under) end
    local function hits(wall,from,to)
        local near,far = 0,1
        for axis=1,3 do
            local way = to[axis]-from[axis]
            local a,b = (wall[2*axis-1]-from[axis])/way,(wall[2*axis]-from[axis])/way
            near,far = math.max(near,math.min(a,b)),math.min(far,math.max(a,b))
        end
        return near<far
    end
    for x=-6.83,6.9,0.1 do
        for _,y in ipairs({0.41,1.11,1.71,2.31,3.51,4.61,5.61,6.51}) do
            for u=-1.1,1.1,0.1 do
                for _,v in ipairs({0.1,0.9,1.7,2.65}) do
                    local free = true
                    for _,wall in ipairs(walls) do
                        if hits(wall,{x,y,-Outlook.depth},{u,v,0}) then free = false break end
                    end
                    assert(not free,("The entrance shows from %.2f / %.2f"):format(x,y))
                end
            end
        end
    end
end

local function check(world)
    assert(#Clubs.sites==3)
    secluded()
    local performers = DJs.new()
    for i,p in ipairs(Clubs.sites) do
        local found = 0
        for _,target in ipairs(Plan.leisure) do if target==p then found=found+1 end end
        assert(found==1,p.name)
        local dj = performers[i].actor
        assert(Look.valid(dj.state.look) and world:blocked(dj.x,dj.z,0.01),dj.name)
        arrivals(world,p)
        enclosed(world,p)
        visit(world,p)
    end
    print("Klint · 3 nightclubs with working entrances, bars, DJs, 72 seats, offices and WC")
end

if ... then return check end
check(require("engine.world").new(Game.layout))
