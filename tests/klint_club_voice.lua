if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Sites = require("games.linden.klint.clubs.sites")
local Shell = require("games.linden.klint.clubs.shell")
local room = Game.layout.room

-- A club name is visible from the street, but only the floor behind the rail belongs to the room.
local function boundary(world,p)
    local o = p.origin
    local cell = world.grid:at(o.x,o.z)
    local hall = assert(room(world,{x=o.x,z=o.z-1}),p.name)
    assert(hall.target==p and hall.title==p.name and hall.door==world:nearDoor(o,Game.reach))
    assert(not room(world,hall.door) and not room(world,{x=o.x,z=o.z-0.2}))
    assert(not room(world,{x=o.x,z=o.z-1,state={floor=1}}))
    assert(not room(world,{x=o.x+7.01,z=o.z-9}) and not room(world,{x=o.x,z=o.z-Shell.back(p)-0.01}))
    assert(Game.location(world,p)==p.name and not room(world,p))
    for _,offset in ipairs(p.arrivalOffsets) do
        assert(not room(world,{x=p.x+offset[1],z=p.z+offset[2]}),p.name)
    end
    local seats = 0
    for _,seat in ipairs(cell.seats) do
        if math.abs(seat.x-o.x)<7 and seat.z<o.z and seat.z>o.z-Shell.back(p) then
            assert(room(world,seat)==hall and Game.location(world,seat)==p.name,p.name)
            seats = seats+1
        end
    end
    local public = {rubyrooms=43,aftercut=12,velvetfinch=17}
    assert(seats==public[p.id]+2,p.name.." including the office and WC")
    if p.id=="rubyrooms" then assert(not room(world,{x=o.x-18,z=o.z-3}),"Lowell Bar") end
end

-- Each diagonal skirts the end of one sliding leaf and passes behind its jamb.
local function listen(world,p,open)
    local o,ruby = p.origin,p.id=="rubyrooms"
    local a,b = Game.spawn(1,"Sam"),Game.spawn(2,"Kim")
    local function speak(from,to,side)
        from.state.mode = 2
        local sent = Game.voice.gain(world,from,to)
        local gain,_,tone = Game.voice.gain(world,from,to,{})
        from.state.mode = 1
        local server = Game.voice.gain(world,from,to)
        local whisper = Game.voice.gain(world,from,to,{})
        if open then
            assert(sent>0.97 and server>0.73,p.name.." open door detour")
            assert(gain>0.9 and tone<0.05 and whisper>0.5,p.name)
            if side==0 then assert(tone==0 and world:trace(from,to)==1,p.name) end
        else
            assert(server==0 and sent>0 and sent<0.7,p.name.." sent through closed door")
            assert(world:trace(from,to)<1,p.name.." open seam "..side)
            assert(gain>0 and gain<0.7 and tone>0.4 and whisper==0,p.name)
        end
    end
    -- A new client snapshot invalidates previously cached paths through the doorway.
    world.heard = nil
    for s=-1,1 do
        a.x,a.y,a.z = o.x+s*(ruby and 1.2 or 1.95),1.66,o.z-1.05
        b.x,b.y,b.z = o.x+s*0.55,1.66,o.z+(s==0 and 0.95 or 0.35)
        assert(not world:blocked(a.x,a.z,Game.radius) and not world:blocked(b.x,b.z,Game.radius))
        speak(a,b,s)
        speak(b,a,s)
        if open and s~=0 and not ruby then
            -- A whisper skimming the thin lining should take no extra detour around the open door.
            a.x,a.z = o.x+s*2.2,o.z-0.95
            b.x,b.z = o.x+s*0.25,o.z+0.2
            assert(not world:blocked(a.x,a.z,Game.radius) and not world:blocked(b.x,b.z,Game.radius))
            local whisper,_,tone = Game.voice.gain(world,a,b,{})
            assert(tone==0 and whisper>0 and whisper==Game.voice.gain(world,a,b),p.name.." pocket muffles whisper")
        end
    end
    for _,z in ipairs({-1.05,0.65}) do
        a.x,b.x,a.z,b.z = o.x-0.4,o.x+0.4,o.z+z,o.z+z
        local gain,_,tone = Game.voice.gain(world,a,b,{})
        assert(Game.voice.gain(world,a,b)==1 and gain==1 and tone==0,p.name.." same side")
    end
    -- The service corridor is in shouting range only when the street door is open. The lobby of Ruby Rooms keeps its hall private.
    a.x,a.z,b.x,b.z = o.x,o.z-Shell.seam(p)-1.84,o.x,o.z+0.95
    a.state.mode = 3
    assert((Game.voice.gain(world,a,b)>0)==(open and not ruby),p.name.." service corridor")
end

-- Traverse both edges and the middle with the actual door controller and moving colliders.
local function visit(world,p)
    local o,guest = p.origin,Game.spawn(1,"Jo")
    local players = {guest}
    guest.x,guest.z = o.x,o.z+0.65
    Game.updateDoors(world,{},3,Game.radius)
    listen(world,p,false)
    boundary(world,p)
    for side=-1,1 do
        world:move(guest,o.x+side*0.77-guest.x,0,Game.radius)
        assert(math.abs(guest.x-o.x-side*0.77)<0.001,p.name)
        for dir=-1,1,2 do
            assert(world:blocked(guest.x,o.z-0.35,Game.radius),p.name)
            guest.move = {x=0,z=dir}
            Game.updateDoors(world,players,0.5,Game.radius)
            assert(world.open[o.door] and not world:blocked(guest.x,o.z-0.35,Game.radius),p.name)
            if side==0 and dir<0 then listen(world,p,true) end
            guest.move = nil
            world:move(guest,0,dir*1.7,Game.radius)
            assert(math.abs(guest.z-o.z-(dir<0 and -1.05 or 0.65))<0.001,p.name)
            assert((room(world,guest)~=nil)==(dir<0) and Game.location(world,guest)==p.name)
            Game.updateDoors(world,players,3,Game.radius)
            assert(not world.open[o.door],p.name)
        end
    end
    listen(world,p,false)
end

local function check(world)
    local heard = world.heard
    for _,p in ipairs(Sites) do visit(world,p) end
    world.heard = heard
    print("Klint · closed club entrances stop whispers at both jambs and open across all three lanes")
end

if ... then return check end
clock = clock or {now=os.clock}
check(require("engine.world").new(Game.layout))
