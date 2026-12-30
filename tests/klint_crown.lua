local Game = require("games.linden")
local Site = require("games.linden.klint.breakers.crown.site")
local Levels = require("games.linden.levels")
local p = Game.spawn(1,"Alex")
local world = require("engine.world").new(Game.layout)
local players = {p}
p.x,p.z = Site.point(0,8.52)

-- Follow the rotated house a few centimetres per tick, including each return landing.
local function walk(u,v)
    local x,z = Site.point(u,v)
    local count = math.ceil(math.sqrt((x-p.x)^2+(z-p.z)^2)/0.07)
    for i=count,1,-1 do
        local ox,oz = p.x,p.z
        local layer = Levels.view(world,p.state.floor)
        local y = layer:height(ox,oz)
        layer:move(p,(x-ox)/i,(z-oz)/i,Game.radius)
        Levels.advance(world,p,oz,ox)
        local actual = Levels.view(world,p.state.floor):height(p.x,p.z)
        assert(math.abs(actual-y)<0.16,("Crown Walk step %.3f to %.3f"):format(y,actual))
    end
    local a,b = Site.localPoint(p.x,p.z)
    assert(math.abs(a-u)+math.abs(b-v)<0.001,
        ("Floor %d, blocked at %.2f / %.2f toward %.2f / %.2f"):format(p.state.floor,a,b,u,v))
end

local function use()
    assert(Game.action(world,p,players,"use"))
    Game.updateDoors(world,players,1,Game.radius)
end

walk(-0.18,7.96)
use()
walk(-0.18,6.36)
use()
walk(0,0)
walk(6.6,0)
for direction=1,-1,-2 do
    for i=1,3 do
        local a,b = Site.centre+direction*0.71,Site.centre-direction*0.71
        walk(a,0)
        walk(a,-5.06)
        walk(b,-5.06)
        walk(b,0)
        local n = direction==1 and i or 3-i
        assert(p.state.floor==n)
        if n>0 then assert(Levels.supports(world.objects,n,p.x,p.z)) end
        if direction==1 and n>0 and n<3 then
            local x,z = n==1 and 1.4 or 0.6,n==1 and 4.455 or 2.66
            walk(b,1.68)
            if n==1 then
                for _,room in ipairs({2.45,-1.1,-4.45}) do
                    walk(room,1.68)
                    use()
                    if room==-1.1 then
                        walk(room,-0.36)
                        walk(-2.24,-0.36)
                        walk(room,-0.36)
                    end
                    walk(room,-2.16)
                    walk(room,1.68)
                    use()
                end
                walk(-4.45,2.77)
                for _,chair in ipairs({-5.01,-6.64}) do
                    walk(chair,2.77)
                    use()
                    assert(p.state.sitting and p.seatObject.shape.id=="klint_wohn_sessel")
                    use()
                    assert(not p.state.sitting)
                end
                walk(-4.45,2.77)
                walk(-4.45,1.68)
            end
            walk(x,1.68)
            walk(x,z-0.61)
            use()
            walk(x,z+0.98)
            walk(x,z-0.61)
            use()
            walk(x,1.68)
            walk(b,1.68)
            walk(b,0)
        end
        if n==3 then
            assert(Game.location(world,p)=="6 Crown Walk · Dachterrasse")
            walk(5.19,1.79)
            walk(0,1.79)
            walk(-0.49,0)
            walk(-0.49,-2.36)
            use()
            assert(p.state.sitting)
            use()
            assert(not p.state.sitting)
            walk(-0.49,0)
            walk(0,1.79)
            local x,z = Site.point(0,2.73)
            assert(Levels.view(world,3):blocked(x,z,Game.radius))
            walk(5.19,1.79)
            walk(5.19,0)
        end
    end
end
walk(0,0)
walk(-0.18,6.36)
use()
walk(-0.18,8.52)
use()
-- The player's radius reaches the slab before their centre reaches the last 30 cm tread.
local function landing(floor,drift,run)
    local visitor = Game.spawn(2,"Kim")
    visitor.state.floor = floor
    visitor.x,visitor.z = 728.801,12598.580
    local x,z = Site.point(drift,1)
    local move = {x=x-Site.x,z=z-Site.z,run=run}
    visitor.yaw = math.atan2(-move.x,-move.z)
    for _,direction in ipairs({1,-1}) do
        for tick=1,80 do
            Game.step(world,visitor,move,1/60)
            local _,v = Site.localPoint(visitor.x,visitor.z)
            assert(not visitor.state.lift and not visitor.state.ragdoll)
            if (v-Site.first)*direction>0.42 then break end
            assert(tick<80,("Crown Walk floor %d stuck at %.4f"):format(floor,v))
        end
        assert(visitor.state.floor==floor+(direction==1 and 1 or 0))
        move.x,move.z = -move.x,-move.z
    end
end
for n=0,2 do
    for _,drift in ipairs({0,-0.16,0.16}) do
        landing(n,drift,false)
        landing(n,drift,true)
    end
end
print("PASS Crown Walk entrance, bedrooms, bathroom, balconies, roof and return")
