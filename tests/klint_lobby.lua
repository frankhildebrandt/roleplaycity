local Game = require("games.linden")
local Site = require("games.linden.klint.kcpd.site")

-- A van must clear both moving leaves, fit below the canopy and dismount in the bay.
local function delivery()
    local world = require("engine.world").new(Game.layout)
    local fleet = require("games.linden.vehicles").new(world)
    world.vehicles = fleet
    local p = Game.spawn(1, "Robin")
    local players = {p}
    local x, z = Site.x + 24.3, Site.z - 10
    local van = fleet:add(402, 7, {x = x, z = z}, math.pi)
    p.x, p.z = x + 1.6, z
    assert(fleet:use(p, players))
    for _ = 1, 900 do
        Game.updateDoors(world, players, 1/60, Game.radius)
        local move = van.z < Site.z + 24 and {forward = van.speed < 12 and 1 or 0} or nil
        assert(fleet:step(p, move, 1/60))
        assert(van.damage == 0, "KCPD intake collision")
        if not move and van.speed == 0 then break end
    end
    assert(van.speed == 0 and math.abs(van.z - Site.z - 30) < 2)
    assert(fleet:use(p, players) and not p.state.car)
    for _ = 1, 60 do Game.updateDoors(world, players, 1/60, Game.radius) end
    assert(world:blocked(Site.x + 26, Site.z + 2, Game.radius), "KCPD gate did not close")
end

-- Walk through the actual moving leaves, including the public route and van intake.
return function(world)
    local p = Game.spawn(1, "Nora")
    local players = {p}
    local function walk(x, z)
        world:move(p, Site.x + x - p.x, Site.z + z - p.z, Game.radius)
        assert(math.abs(p.x - Site.x - x) + math.abs(p.z - Site.z - z) < 0.001,
            ("KCPD lobby blocked toward %.2f / %.2f at %.2f / %.2f"):format(x, z, p.x - Site.x, p.z - Site.z))
    end
    local function use(verb)
        local action, door = Game.interaction(world, p, players)
        assert(action == verb and door.floor == 0,
            ("KCPD expected %s at %.2f / %.2f, got %s"):format(verb, p.x - Site.x, p.z - Site.z, action))
        assert(Game.action(world, p, players, "use"))
        Game.updateDoors(world, players, 0.8, Game.radius)
        assert(world:blocked(door.x, door.z, Game.radius) == (verb == "close"))
        return door
    end
    local function cross(x, z, dx, dz)
        walk(x - dx, z - dz)
        local door = use("open")
        walk(x + dx, z + dz)
        assert(use("close") == door)
    end
    local function sit(id)
        local verb, seat = Game.interaction(world, p, players)
        assert(verb == "sit" and seat.object.shape.id == id, "KCPD seat expected: " .. id)
        assert(Game.action(world, p, players, "use") and p.state.sitting)
        assert(Game.action(world, p, players, "use") and not p.state.sitting)
        return seat.object
    end
    -- Reach the public press room and the speaker's side of the lectern without a staff key.
    local function press()
        walk(0, 5.25)
        walk(-5.22, 5.25)
        cross(-6.8, 5.25, -0.8, 0)
        for _, x in ipairs({-10.34, -11.72, -13.1}) do
            local aisle = x - 0.69
            walk(aisle, 5.25)
            for _, z in ipairs({3.28, 4.14, 6.36, 7.22}) do
                walk(aisle, z)
                local chair = sit("polizei_stuhl")
                assert(math.abs(chair.x - Site.x - x) < 0.01 and math.abs(chair.z - Site.z - z) < 0.2)
            end
            walk(aisle, 5.25)
        end
        walk(-14.53, 5.25)
        walk(-14.53, 4.1)
        walk(-16.42, 4.1)
        walk(-16.42, 5.25)
        assert(world:blocked(Site.x - 15.58, Site.z + 5.25, Game.radius))
        walk(-16.42, 6.4)
        walk(-14.53, 6.4)
        walk(-14.53, 5.25)
        cross(-6.8, 5.25, 0.8, 0)
        walk(0, 5.25)
    end
    local function washroom(x, a, b)
        walk(x, 9.84)
        cross(x, 11, 0, 0.8)
        walk(x, 14.36)
        for _, u in ipairs({a, b}) do
            walk(u, 14.36)
            cross(u, 15.9, 0, 0.8)
            walk(u, 17.45)
            sit("polizei_wc")
            cross(u, 15.9, 0, -0.8)
            walk(u, 14.36)
        end
        walk(x, 14.36)
        cross(x, 11, 0, -0.8)
        walk(x, 9.84)
    end

    p.x, p.z, p.state.floor = Site.x, Site.z + 0.75, 0
    p.move = {x = 0, z = 1}
    Game.updateDoors(world, players, 0.4, Game.radius)
    p.move = nil
    walk(0, 5.84)
    walk(9, 5.84)
    walk(9, 3.48)
    for _, x in ipairs({10.29, 8.12, 5.95}) do
        walk(x, 3.48)
        sit("polizei_wartebank")
    end
    walk(0, 5.84)
    press()
    walk(-5.23, 5.25)
    for _, z in ipairs({3.04, 7.54}) do
        walk(-5.23, z)
        sit("polizei_wartebank")
    end
    walk(-5.23, 9.84)
    washroom(-15, -16.5, -13.5)
    washroom(-9, -10.75, -8.25)
    walk(0, 9.84)
    cross(0, 12, 0, 0.8)
    walk(0, 18.5)

    walk(0, 13.2)
    for _, x in ipairs({6.1, 13.1}) do
        walk(x, 13.2)
        cross(x, 14.4, 0, 0.8)
        walk(x, 17.28)
        sit("polizei_stuhl")
        cross(x, 14.4, 0, -0.8)
        walk(x, 13.2)
    end
    assert(world:blocked(Site.x + 11, Site.z + 17.28, Game.radius))
    walk(-4, 13.2)
    for _, z in ipairs({22, 37}) do
        walk(-4, z)
        cross(-9, z, -0.8, 0)
        walk(-11.4, z)
        sit("polizei_stuhl")
        cross(-9, z, 0.8, 0)
        walk(-4, z)
    end
    local mirrors = {}
    for _, pane in ipairs(world.objects.worldMirrors) do mirrors[pane.key] = pane end
    for z, direction in pairs({[25] = -1, [34] = 1}) do
        local pane = mirrors["kcpd:" .. z]
        assert(pane and pane.nz == direction, "KCPD mirror should face the interview table")
        assert(world:blocked(Site.x - 13.35, Site.z + z, Game.radius), "KCPD observation window")
    end

    local function observerSeat(aisle, seat)
        walk(-10.95, aisle)
        for _, x in ipairs({-12.41, -14.29}) do
            walk(x, aisle)
            walk(x, seat)
            sit("polizei_drehstuhl")
            walk(x, aisle)
        end
        walk(-10.95, aisle)
    end
    walk(-4, 27.25)
    cross(-9, 27.25, -0.8, 0)
    walk(-10.95, 27.25)
    observerSeat(28.36, 27.6)
    cross(-10.95, 29.5, 0, 0.8)
    observerSeat(30.64, 31.4)
    walk(-10.95, 31.75)
    cross(-9, 31.75, 0.8, 0)
    walk(-4, 31.75)
    walk(-4, 30)
    cross(4, 30, 0.8, 0)
    cross(18, 30, 0.8, 0)
    walk(24, 30)
    cross(18, 30, -0.8, 0)
    for _,x in ipairs({6.11,12.65}) do
        walk(x,30)
        cross(x,27.76,0,-0.8)
        walk(x,22)
        cross(x,27.76,0,0.8)
        walk(x,30)
    end
    walk(16,30)
    cross(16,32,0,0.8)
    walk(16,40.6)
    for _,x in ipairs({10.16,5.16}) do
        walk(x,40.6)
        cross(x,39,0,-0.8)
        walk(x,35.5)
        cross(x,32,0,-0.8)
        cross(x,32,0,0.8)
        walk(x,35.5)
        cross(x,39,0,0.8)
        walk(x,40.6)
    end
    walk(5.16,43)
    for x = -15, 15, 5 do
        walk(x, 43)
        cross(x, 44, 0, 0.8)
        walk(x, 47)
        cross(x, 44, 0, -0.8)
        walk(x, 43)
    end
    delivery()
end
