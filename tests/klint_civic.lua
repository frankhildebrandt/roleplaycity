local Game = require("games.linden")
local shift = require("tests.shift")
local Acts = require("games.linden.activities")
local Levels = require("games.linden.levels")
local Sites = require("games.linden.klint.civic.sites")

local function checkDoors(world)
    local seen = {}
    for _,d in ipairs(world.objects.klintDoors) do
        if d.id>=16110000 and d.id<16120000 then
            assert(not seen[d.id])
            seen[d.id] = true
            local view = Levels.view(world,d.floor)
            for side=-1,1,2 do
                assert(not view:blocked(d.x+d.sin*side*0.9,d.z+d.cos*side*0.9,Game.radius),d.id)
            end
        end
    end
end

-- Exercise the streamed collision grid, including the two separate court routes.
return function(world)
    checkDoors(world)
    local p = Game.spawn(1,"Alex")
    local players = {p}
    local site
    local function start(s,x,z,n)
        site = s
        p.x,p.z,p.state.floor = s.x+x,s.z+z,n or 0
    end

    local function walk(x,z)
        local tx,tz = site.x+x,site.z+z
        local count = math.ceil(math.sqrt((tx-p.x)^2+(tz-p.z)^2)/0.07)
        for i=count,1,-1 do
            local ox,oz = p.x,p.z
            local layer = Levels.view(world,p.state.floor)
            local before = layer:height(ox,oz)
            layer:move(p,(tx-ox)/i,(tz-oz)/i,Game.radius)
            Levels.advance(world,p,oz,ox)
            Acts.tick(p,0.04)
            local after = Levels.view(world,p.state.floor):height(p.x,p.z)
            assert(math.abs(after-before)<0.16,("Step %.2f to %.2f in %s"):format(before,after,site.address))
        end
        assert(math.abs(p.x-tx)+math.abs(p.z-tz)<0.001,
            ("%s floor %d blocked at %.2f / %.2f toward %.2f / %.2f"):format(
                site.address,p.state.floor,p.x-site.x,p.z-site.z,x,z))
    end

    local function use()
        assert(Game.action(world,p,players,"use"))
        Game.updateDoors(world,players,0.8,Game.radius)
    end

    local function flight(x,z,sign)
        local level = p.state.floor
        walk(x+sign*0.85,z+1.5)
        walk(x+sign*0.85,z-5.5)
        walk(x-sign*0.85,z-5.5)
        walk(x-sign*0.85,z+1.5)
        assert(p.state.floor==level+sign)
        local layer = Levels.view(world,p.state.floor)
        assert(math.abs(layer:height(p.x,p.z)-site.y-p.state.floor*Sites.pitch)<0.001)
    end

    for _,s in ipairs(Sites) do
        local front = s.d/2*s.front
        start(s,0,front+s.front)
        assert(world:blocked(s.x,s.z+front,Game.radius))
        assert(world:blocked(s.x+3,s.z+front,Game.radius))
        p.move = {x=0,z=-s.front}
        Game.updateDoors(world,players,0.8,Game.radius)
        p.move = nil
        walk(0,3.5)
        Game.updateDoors(world,players,3,Game.radius)
        local a = s.stairs[1]
        for i=1,s.top do flight(a.x,a.z,1) end
        for i=1,s.top do flight(a.x,a.z,-1) end
        walk(0,3.5)
    end

    -- The public may not operate either interlock. An on-duty officer can escort a player.
    start(Sites[2],0,-16.45)
    assert(not Game.action(world,p,players,"use"))
    shift(p,1)
    use()
    walk(0,-5.1)
    walk(2.1,-5.1)
    use()
    walk(6,-5.1)
    walk(6,-4)
    flight(10,-5.5,1)
    walk(8.43,-3.84)
    use()
    walk(6.65,-3.84)
    walk(8.43,-3.84)

    -- One flight higher the way leads through the holding cell straight into the dock.
    flight(10,-5.5,1)
    walk(12.55,-4)
    walk(12.55,-7)
    use()
    walk(15.2,-7)
    walk(15.2,-3.1)
    use()
    walk(15.2,-0.9)
    shift(p)
    Game.updateDoors(world,players,3,Game.radius)
    assert(Levels.view(world,2):blocked(site.x+15.2,site.z-2.2,Game.radius))
    assert(not Game.action(world,p,players,"use"))

    -- Judge and public reach the second courtroom through separate doors.
    for _,z in ipairs({-0.5,13.4}) do
        start(site,0.6,z,2)
        use()
        walk(2.5,z)
        walk(0.6,z)
        use()
    end

    for i,coords in ipairs({{12.8,-12.45},{12.8,11},{1.8,-3.3}}) do
        local x,z = unpack(coords)
        start(Sites[i],x-0.9,z)
        use()
        walk(x+1.1,z)
        walk(x-0.9,z)
        use()
    end
    start(Sites[2],2.58,5.61,1)
    use()
    assert(p.state.sitting)
    use()
    assert(not p.state.sitting)

    -- Walk in from the hall, then lie down and stand up at every bunk.
    for side=-1,1,2 do
        for _,z in ipairs({-10.9,10.9}) do
            start(Sites[3],side*0.9,z,1)
            use()
            local center = side*5.25
            walk(center,z)
            for sign=-1,1,2 do
                for i=-1,1,2 do
                    walk(center+sign*1.27,z+i*2.18)
                    use()
                    assert(p.state.bed)
                    use()
                    assert(not p.state.bed)
                    walk(center,z)
                end
            end
            walk(side*0.9,z)
            use()
        end
    end
end
