local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Route = require("games.linden.klint.expressway.route")
local Lane = require("games.linden.klint.expressway.auxiliary")
local Deck = require("games.linden.klint.expressway.deck")
local Collision = require("games.linden.vehicles.collision")
local world = require("engine.world").new(Game.layout)
local upper = Levels.view(world,Route.level)
local fleet = {list={},world=world}
local outer = 6.4
local shoulder = Lane.edge+Lane.width-0.25

-- Sweep all lanes with a full-size chassis. Sample pedestrian contacts separately.
local function clear(x,z,yaw,y)
    local level = y and Route.layer(x,y,z) or Route.level
    local upper = Levels.view(world,level)
    local height = Route.deck(x,z,level)
    local where = ("Crossing at %.2f / %.2f"):format(x,z)
    assert(height and upper:height(x,z) == height,where)
    assert(not Collision.blocked(fleet,{},x,height,z,yaw),"Vehicle · "..where)
    assert(not upper:blocked(x,z,Game.radius),"Pedestrian · "..where)
end

for _,module in ipairs({"clover","feeds"}) do
    for _,path in ipairs(require("games.linden.klint.expressway."..module).paths) do
        for i=2,#path do
            local a,b = path[i-1],path[i]
            local yaw = math.atan2(b.x-a.x,b.z-a.z)
            for j=0,5 do
                local t = j/5
                clear(a.x+t*(b.x-a.x),a.z+t*(b.z-a.z),yaw,a.y+t*(b.y-a.y))
            end
        end
    end
end
assert(#require("games.linden.klint.expressway.clover").paths==4)
require("tests.klint_cushions")(world)
require("tests.klint_ramps")(world)
require("tests.klint_retaining")
assert(not Route.deck(24,12072))
local walker = {x=24-outer,z=12150,state={floor=Route.lower}}
for i = 12151,12577 do
    Levels.view(world,walker.state.floor):move(walker,0,1,Game.radius)
    assert(math.abs(walker.z-i)<0.001,"Blocked ramp at "..i.." "..walker.z.." "..tostring(walker.state.floor))
    Levels.advance(world,walker)
end
assert(walker.state.floor == 0)
for _, x in ipairs({216,312,408,504,600,984}) do
    local under = {x=x,z=12159,state={}}
    for j = 1,18 do
        world:move(under,0,1,Game.radius)
        Levels.advance(world,under)
        assert((under.state.floor or 0) == 0 and math.abs(under.z-12159-j) < 0.001,"Blocked street at "..x)
    end
end

for _, x in ipairs({68,792}) do
    assert(world.terrain.blocked(x,12170) and not upper:blocked(x,12170,Game.radius))
    assert(upper:blocked(x,12168,Game.radius) and upper:blocked(x,12168+Deck.rail,Game.radius))
end
for _, x in ipairs({144,240,336,528,624}) do
    local z = 12168+Deck.column
    assert(world:blocked(x,z,Game.radius) and not upper:blocked(x,z-0.6,Game.radius))
end

-- Both carriageways form a continuous circuit, including every mitred joint.
local Belt = require("games.linden.klint.expressway.belt")
for _,p in ipairs(Belt.spans) do
    for _,v in ipairs({-outer,-2,2,outer}) do
        local first,last = -p.length/2+p.left*v,p.length/2+p.right*v
        local count = math.ceil(last-first)
        for i = 0,count do
            local u = first+(last-first)*i/count
            clear(p.x+u*p.c+v*p.s,p.z-u*p.s+v*p.c,p.yaw+math.pi/2)
        end
    end
end
for _,v in ipairs({-outer,-2,2,outer}) do
    for z=math.abs(v)>4 and 12149 or 12168,12576 do clear(24+v,z,0,Route.spur(z)) end
end
-- Sample the full weaving lanes, the tapers and the rail on the climbing spur.
for _,cx in ipairs({-168,984}) do
    for side=-1,1,2 do
        for z=11892,11964 do
            clear(cx+side*Lane.centre,z,0,9)
            assert(upper:blocked(cx+side*shoulder,z,Game.radius))
        end
    end
end
for side=-1,1,2 do
    for z=12264,12352 do
        local f = math.max(0,(z-12316)/36)
        local y = Route.spur(z)
        clear(24+side*(Lane.centre+(outer-Lane.centre)*f),z,0,y)
        local x = 24+side*(shoulder-Lane.width*f)
        local view = Levels.view(world,Route.layer(x,y,z))
        assert(view:blocked(x,z,Game.radius),"Missing harbour guardrail at "..z)
    end
end

-- Every luminaire over the lower deck lights both carriageways below its own heads.
local lamps = 0
require("games.linden.klint.expressway").lights({light=function(_,x,y,z)
    assert(math.abs(math.abs(x-24)-3.2) < 0.01 and math.abs(y-Route.spur(z)-6.96) < 0.01, "Lamp beside its luminaire")
    lamps = lamps+1
end},{x=48,z=12240},1)
assert(lamps == 2, "Dark luminaire above the spur")
print(("Klint Beltway · %.2f km on four lanes"):format(Belt.length/1000))
require("tests.klint_speed")
