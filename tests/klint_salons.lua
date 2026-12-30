local Game = require("games.linden")
local Acts = require("games.linden.activities")
local Levels = require("games.linden.levels")
local Salons = require("games.linden.klint.salons")
local Cellar = require("games.linden.klint.salons.cellar")
local Studios = require("games.linden.tattoos.studios")
local Look = require("games.linden.character.look")
local Layer = require("games.linden.tattoos.layer")
local Ink = require("games.linden.tattoos.service")
local venue = require("games.linden.character.venues")

-- Exercise the server's actual acceptance paths without writing a profile.
local function service(p,site)
    p.created = true
    Game.characters.join(p)
    local look = Look.decode(p.state.look)
    if site.number then
        assert(Studios.at(p)==site.number and Studios.at(Studios.center(site.number))==site.number)
        local exchange = {sim={players={p},tick=1},send=function() end}
        Ink.join(exchange,p)
        local layer = Layer.encode({body=look.body,face=209,u=1441,v=101,motif=64,dye=10,size=121,angle=359})
        Ink.change(exchange,p,p.book.token.." 0 "..site.number.." "..layer)
        assert(p.book.count==1 and p.book.pages[1]==layer)
    else
        local kind,target = venue(p)
        assert(kind=="salon" and target==site)
        look.hair = look.hair%Look.limits.hair+1
        assert(Game.characters.equip(p,Look.encode(look)))
        assert(Look.decode(p.state.look).hair==look.hair)
    end
end

local function visit(world,site)
    local p = Game.spawn(1,"Robin")
    local o = site.origin
    p.x,p.z,p.state.floor = site.x,site.z,0
    local players = {p}
    local cell = world.grid:at(o.x,o.z)
    assert(cell.salonHouse and cell.salonHouse.rebuilt and cell.salonHouse.address==site.address,site.name)
    local function view()
        return Levels.view(world,p.state.floor)
    end
    local function walk(x,depth)
        local tx,tz = o.x+x,o.z-depth
        local count = math.ceil(math.max(math.abs(tx-p.x),math.abs(tz-p.z))/0.08)
        for i=count,1,-1 do
            local px,pz = p.x,p.z
            view():move(p,(tx-px)/i,(tz-pz)/i,Game.radius)
            Levels.advance(world,p,pz,px)
            Acts.tick(p,1/30)
        end
        assert(math.abs(p.x-tx)+math.abs(p.z-tz)<0.001,
            ("%s blocked at %.2f/%.2f to %.2f/%.2f"):format(site.name,p.x-o.x,o.z-p.z,x,depth))
    end
    local function toggle(action)
        local verb,door = Game.interaction(world,p,players)
        assert(verb==action and door.id>=16150000 and door.id<16160000,site.name)
        assert(Game.action(world,p,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
        assert(view():blocked(door.x,door.z,Game.radius)==(action=="close"))
    end
    local function entry(direction)
        p.move = {x=0,z=direction}
        Game.updateDoors(world,players,0.4,Game.radius)
        p.move = nil
        assert(not world:blocked(o.x,o.z,Game.radius))
    end
    assert(not venue(p) and not Studios.at(p))
    assert(world:blocked(o.x,o.z,Game.radius) and world:blocked(o.x+3,o.z,Game.radius))
    walk(0,-1)
    entry(-1)
    walk(0,2.9)
    Game.updateDoors(world,players,3,Game.radius)
    if site.floor==1 then
        assert(not Studios.at(p))
        walk(Cellar.lane,2.9)
        walk(Cellar.lane,6.6)
        assert(p.state.floor==1 and not Studios.at(p))
        assert(view():height(p.x,p.z)<0 and view():height(p.x,p.z)>Cellar.base)
        walk(Cellar.lane,9.5)
        assert(view():height(p.x,p.z)==Cellar.base and Cellar.base>world.terrain.level(p.x,p.z))
        assert(world.terrain.bed(p.x,p.z,0)<Cellar.base)
        walk(0,9.5)
    end
    walk(0,site.offset+4.8)
    assert(Game.location(world,p)==(site.floor==1 and site.name.." · Keller" or site.name))
    service(p,site)
    local aisle = site.offset+7.61
    walk(0,aisle)
    for _,x in ipairs({-3.34,4.04}) do
        walk(x,aisle)
        toggle("open")
        walk(x,site.offset+9.48)
        assert(not venue(p) and not Studios.at(p))
        toggle("close")
        local seat = x<0 and -3.74 or site.half-0.8
        walk(seat,site.offset+9.48)
        walk(seat,site.offset+10.52)
        local verb,chair = Game.interaction(world,p,players)
        assert(verb=="sit" and chair.object.shape.id==(x<0 and "polizei_drehstuhl" or "polizei_wc"))
        assert(Game.action(world,p,players,"use") and p.state.sitting)
        assert(Game.action(world,p,players,"use") and not p.state.sitting)
        walk(seat,site.offset+9.48)
        walk(x,site.offset+9.48)
        toggle("open")
        walk(x,aisle)
        toggle("close")
        walk(0,aisle)
    end
    if site.floor==1 then
        walk(0,9.5)
        walk(Cellar.lane,9.5)
        walk(Cellar.lane,2.9)
        assert(p.state.floor==0)
    end
    walk(0,2.9)
    walk(0,1)
    entry(1)
    walk(0,-3.5)
    Game.updateDoors(world,players,3,Game.radius)
    assert(world:blocked(o.x,o.z,Game.radius))
end

return function(world)
    for _,s in ipairs(Salons.sites) do visit(world,s) end
end
