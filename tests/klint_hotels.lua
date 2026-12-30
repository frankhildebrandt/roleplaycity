local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Lift = require("games.linden.klint.kcpd.lift")
local Interior = require("games.linden.klint.hotels.interior")
local Sites = require("games.linden.klint.hotels.sites")
local Rest = require("games.linden.rest")

local function tour(world,s)
    local p,other = Game.spawn(1,"Nora"),Game.spawn(2,"Emil")
    local players = {p,other}
    local function step()
        Game.updateDoors(world,players,0.84,Game.radius)
        p.move=nil
        Game.step(world,p,nil,0.84)
    end
    local function walk(x,z)
        local n = p.state.floor
        local layer = Levels.view(world,n)
        layer:move(p,s.x+x-p.x,s.z+z-p.z,Game.radius)
        Levels.advance(world,p)
        assert(n==p.state.floor and math.abs(p.x-s.x-x)+math.abs(p.z-s.z-z)<0.001,
            ("%s floor %d blocked towards %.2f / %.2f at %.2f / %.2f"):format(
                s.name,n,x,z,p.x-s.x,p.z-s.z))
    end
    local function open()
        local action,d = Game.interaction(world,p,players)
        assert(action=="open" and d.floor==p.state.floor,s.name.." door "..tostring(action))
        assert(Game.action(world,p,players,"use"))
        step()
        assert(not Levels.view(world,p.state.floor):blocked(d.x,d.z,Game.radius))
        return d
    end
    local function ride(n)
        assert(Lift.at(p)==s and Game.action(world,p,players,"lift:"..n))
        assert(p.state.floor==n and Game.state.decode(Game.state.encode(p.state)).floor==n)
        assert(math.abs(Levels.view(world,n):height(p.x,p.z)-s.heights[n])<0.001)
        assert(n==0 or Levels.supports(world.objects,n,p.x,p.z))
    end
    local cell=world.grid:at(s.x,s.z)
    assert(cell.hotel==s and not world:blocked(s.x,s.z,Game.radius))
    p.x,p.z=s.x,s.z-s.d/2-1.11
    assert(not Game.action(world,p,players,"lift:1"))
    p.move={x=0,z=1}
    step()
    walk(0,0)
    for _,x in ipairs({-9,9}) do
        walk(x,0)
        walk(x,4.2)
        open()
        walk(x,6.52)
        walk(x,0)
    end
    walk(s.lift+3.16,0)
    p.move={x=-1,z=0}
    step()
    walk(s.lift,0)
    other.x,other.z,other.state.floor=p.x,p.z,1
    assert(not Game.action(world,p,players,"lift:1"))
    other.state.floor=2
    ride(1)
    local client = Interior.new()
    client.site,client.floor=s,1
    assert(client:visible(p) and not client:visible(other))
    other.state.floor=1
    assert(client:visible(other))
    other.x,other.z=0,0
    p.move={x=1,z=0}
    step()
    walk(s.lift+3.16,0)
    local count = 0
    for _,d in ipairs(s.guest.doors) do
        if d.style=="crown" then
            local side=d.z/2
            walk(d.x,0)
            walk(d.x,side*1.17)
            local door = open()
            assert(Levels.view(world,2):blocked(door.x,door.z,Game.radius))
            walk(d.x,side*6.32)
            local bath = d.x+side*((s.width-4.62)/s.rooms-0.41)
            walk(bath,side*6.32)
            open()
            walk(bath,side*4.11)
            walk(bath,side*6.32)
            walk(d.x,side*6.32)
            walk(d.x,0)
            count=count+1
        end
    end
    assert(count==s.rooms)
    walk(s.lift+3.16,0)
    p.move={x=-1,z=0}
    step()
    walk(s.lift,0)
    for n=2,6 do ride(n) end
    local record = assert(Game.profile.encode(p))
    assert(Game.profile.restore(world,other,{},record,Game.radius) and other.state.floor==6)
    ride(0)
    local beds = world.objects.hotels[s]
    for n=1,6 do
        assert(#beds[n]>=s.rooms)
        for i,bed in ipairs(beds[n]) do
            p.x,p.z=bed:point(0,bed.halfLength+0.41)
            p.state.floor=n
            assert(Rest.get(world,bed.id)==bed)
            assert(Rest.nearest(world,p,players)==bed,("%s bed %d/%d"):format(s.name,n,i))
            assert(Game.action(world,p,players,"use") and p.state.bed==bed.id)
            assert(Game.state.decode(Game.state.encode(p.state)).bed==bed.id)
            other.x,other.z,other.state.floor=p.standing.x,p.standing.z,n
            assert(not Rest.nearest(world,other,players))
            other.state.floor=n%6+1
            assert(Rest.nearest(world,other,players)==beds[other.state.floor][i])
            assert(Game.action(world,p,players,"use") and not p.state.bed)
        end
    end
end

return function(world)
    for _,s in ipairs(Sites) do tour(world,s) end
end
