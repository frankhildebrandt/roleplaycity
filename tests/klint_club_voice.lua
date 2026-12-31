if not ... then package.path = "./?.lua;./?/init.lua;" .. package.path end
local Game = require("games.linden")
local Sites = require("games.linden.klint.clubs.sites")

-- Each diagonal skirts the end of one sliding leaf and passes behind its jamb.
local function listen(world,p,open)
    local o = p.origin
    local a,b = Game.spawn(1,"Sam"),Game.spawn(2,"Kim")
    local function speak(from,to,side)
        from.state.mode = 2
        local gain,_,tone = Game.voice.gain(world,from,to,{})
        from.state.mode = 1
        local whisper = Game.voice.gain(world,from,to,{})
        if open then
            assert(gain>0.9 and tone<0.05 and whisper>0.5,p.name)
            if side==0 then assert(tone==0 and world:trace(from,to)==1,p.name) end
        else
            assert(world:trace(from,to)<1,p.name.." open seam "..side)
            assert(gain>0 and gain<0.7 and tone>0.4 and whisper==0,p.name)
        end
    end
    -- A new client snapshot invalidates previously cached paths through the doorway.
    world.heard = nil
    for s=-1,1 do
        a.x,a.y,a.z = o.x+s*1.95,1.66,o.z-1.05
        b.x,b.y,b.z = o.x+s*0.55,1.66,o.z+(s==0 and 0.95 or 0.35)
        assert(not world:blocked(a.x,a.z,Game.radius) and not world:blocked(b.x,b.z,Game.radius))
        speak(a,b,s)
        speak(b,a,s)
    end
end

-- Traverse both edges and the middle with the actual door controller and moving colliders.
local function visit(world,p)
    local o,guest = p.origin,Game.spawn(1,"Jo")
    local players = {guest}
    guest.z = o.z+0.65
    Game.updateDoors(world,{},3,Game.radius)
    listen(world,p,false)
    for side=-1,1 do
        guest.x = o.x+side*0.77
        for dir=-1,1,2 do
            assert(world:blocked(guest.x,o.z-0.35,Game.radius),p.name)
            guest.move = {x=0,z=dir}
            Game.updateDoors(world,players,0.5,Game.radius)
            assert(world.open[o.door] and not world:blocked(guest.x,o.z-0.35,Game.radius),p.name)
            if side==0 and dir<0 then listen(world,p,true) end
            guest.move = nil
            world:move(guest,0,dir*1.7,Game.radius)
            assert(math.abs(guest.z-o.z-(dir<0 and -1.05 or 0.65))<0.001,p.name)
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
