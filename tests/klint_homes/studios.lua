-- Towers with music studios: use every seat from the street to the roof, climb the central stair past the sealed
-- storeys and ride both lifts at once.
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Lift = require("games.linden.klint.homes.lift")
local Stock = require("games.linden.klint.homes.stock")
local usable = require("tests.usable")
local world = require("engine.world").new(Game.layout)

local function person(id,x,z)
    local p = Game.spawn(id,"Nora")
    p.x,p.z = x,z
    return p
end

-- Walk straight to a place in the frame of the house and report the steepest step on the way.
local function walk(b,p,u,v)
    local x,z = b:point(u,v)
    for _=1,400 do
        local far = math.sqrt((x-p.x)^2+(z-p.z)^2)
        if far<0.02 then return end
        local part,px,pz,n = math.min(1,0.1/far),p.x,p.z,p.state.floor or 0
        local before = Levels.view(world,n):height(px,pz)
        Levels.view(world,n):move(p,(x-px)*part,(z-pz)*part,Game.radius)
        Levels.advance(world,p,pz,px)
        local rise = math.abs(Levels.view(world,p.state.floor or 0):height(p.x,p.z)-before)
        assert(rise<0.4,("%s jumps %.2f m at %.1f / %.1f"):format(b.id,rise,b:locate(p.x,p.z)))
    end
    error(("%s: no way to %.1f / %.1f on level %d"):format(b.id,u,v,p.state.floor or 0))
end

-- Up and down again. Every sealed door stays shut.
local function climb(b)
    local a = b.ascent
    local function at(w,s) return a.x+w*a.dir,a.z+s*a.side end
    local near,far = -0.8,a.run+0.8
    local p = person(1,b:point(at(near,0)))
    local sealed = 0
    for n=0,b.top do
        for _,free in ipairs(a.free) do
            if free.level==n then
                local x,z = b:point(at(free.far and far or near,0))
                local q = person(2,x,z)
                q.state.floor = n
                assert(Levels.view(world,n):blocked(x,select(2,b:point(0,a.door)),Game.radius),b.id.." storey "..free.name)
                assert(Game.interaction(world,q,{q})~="door",b.id.." storey "..free.name.." opens")
                sealed = sealed+1
            end
        end
        walk(b,p,at(near,0.72))
        walk(b,p,at(far,0.72))
        if n<b.top then
            walk(b,p,at(far,-0.72))
            walk(b,p,at(near,-0.72))
        end
    end
    assert(p.state.floor==b.top and math.abs(Levels.view(world,b.top):height(p.x,p.z)-b.y-b.heights[b.top])<0.01,b.id)
    for n=b.top,1,-1 do
        walk(b,p,at(far,0.72))
        walk(b,p,at(near,0.72))
        walk(b,p,at(near,-0.72))
        walk(b,p,at(far,-0.72))
        assert((p.state.floor or 0)==n-1,b.id)
    end
    walk(b,p,at(near,0.72))
    assert(sealed>0,b.id)
    return sealed
end

-- Two people press different buttons in the two cars. Nobody moves with the other.
local function ride(b)
    local first,second = b.plans[0].lifts[1],b.plans[0].lifts[2]
    local p,q = person(1,b:point(first.x,first.z)),person(2,b:point(second.x,second.z))
    assert(Lift.cabin(p) and Lift.cabin(q),b.id)
    for n=b.top,0,-1 do
        assert(b.plans[n].lifts[1].x==first.x and b.plans[n].lifts[2].x==second.x,b.id)
        local other = b.top-n
        if n~=(p.state.floor or 0) then assert(Game.action(world,p,{p,q},"lift:"..n),b.id) end
        if other~=(q.state.floor or 0) then assert(Game.action(world,q,{p,q},"lift:"..other),b.id) end
        assert((p.state.floor or 0)==n and (q.state.floor or 0)==other,b.id)
        for _,r in ipairs({p,q}) do assert(not Levels.view(world,r.state.floor or 0):blocked(r.x,r.z,Game.radius),b.id) end
    end
end

local towers = 0
for _,b in ipairs(Stock.all()) do
    if b.ascent then
        towers = towers+1
        local sealed = climb(b)
        ride(b)
        local x,z = b:point(b.plans[0].doors[1].x,b.d/2+1.2)
        local seats = usable(world,{home=b,x1=b.x-b.w/2-0.5,x2=b.x+b.w/2+0.5,
            z1=math.min(b.z,z-0.6)-(z<b.z and 0 or b.d/2),z2=math.max(b.z,z+0.6)+(z<b.z and b.d/2 or 0),start={x=x,z=z}})
        print(("%s · %d seats, %d sealed storeys"):format(b.address,seats,sealed))
    end
end
assert(towers==2,"Both studio towers belong to the stock")
