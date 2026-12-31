local Game = require("games.linden")
local Site = require("games.linden.klint.kcpd.site")
local Levels = require("games.linden.levels")
local Catalog = require("games.linden.jobs.catalog")
local Locks = require("games.linden.jobs.locks")

-- Reproduce each small movement, including the exact seam between the two storeys.
return function(world)
    local p = Game.spawn(1,"Alex")
    Locks.prepare(world)
    world.jobs = Catalog.new()
    world.locks, p.rank = Locks.new(world,world.jobs), world.jobs.ranks[2]
    p.state.floor,p.x,p.z = 4,Site.x+1,Site.z+31
    local last = Site.heights[4]
    local players = {p}
    local function use(action)
        assert(Game.action(world,p,players,action),action)
        Game.updateDoors(world,players,1,Game.radius)
    end
    for _,point in ipairs({{0,19.1},{1,30.52}}) do
        p.x,p.z = Site.x+point[1],Site.z+point[2]
        use("lock")
        local door = assert(require("games.linden.klint.kcpd.access").door(world,p))
        local synced = {}
        world:openDoorsNear(p,10,function(id) synced[id]=true end)
        assert(synced[door.lockId] and not synced[door.id])
        p.move = {x=0,z=1}
        Game.updateDoors(world,players,0.65,Game.radius)
        assert(not Game.action(world,p,players,"use") and not world.open[door.id])
        p.move = nil
        use("lock")
        assert(not world.open[door.lockId])
    end
    use("use")
    local function step(x,z)
        local old = p.z
        local dx,dz = Site.x+x-p.x,Site.z+z-p.z
        Levels.view(world,p.state.floor):move(p,dx,dz,Game.radius)
        Levels.advance(world,p,old)
        local y = Levels.view(world,p.state.floor):height(p.x,p.z)
        assert(math.abs(p.x-Site.x-x)+math.abs(p.z-Site.z-z)<0.001 and math.abs(y-last)<0.20,
            ("Stair %d, target %.2f / %.2f at %.2f / %.2f, height %.2f -> %.2f"):format(
                p.state.floor,x,z,p.x-Site.x,p.z-Site.z,last,y))
        last = y
    end
    for s=1,-1,-2 do
        for i=1,#Site.order-1 do
            local level = Site.order[s==1 and i+1 or #Site.order-i]
            for j=0,72 do step(s,30.8+j/10) end
            for j=1,20 do step(s*(1-j/10),38) end
            for j=1,72 do step(-s,38-j/10) end
            assert(p.state.floor==level and math.abs(Site.heights[level]-last)<0.001)
            for j=1,20 do step(s*(j/10-1),30.8) end
            p.state.wave = 2
            local copy = assert(Game.state.decode(Game.state.encode(p.state)))
            assert(copy.floor==level and copy.wave==2)
        end
    end
end
