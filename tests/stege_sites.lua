local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Plan = require("games.linden.walkways.plan")
local Draw = require("games.linden.walkways.draw")
local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local world = require("engine.world").new(Game.layout)
local deck = Levels.view(world, Plan.level)
local abs = math.abs
Game.prepare(world)

-- Keep all pre-existing destinations, portals, parking and road verges clear, even after a tile reload.
local function footprint(site)
    local x, z = Plan.point(site, -0.78, -site.length/2)
    local w, d = site.half + 1.36, site.length/2 + 2.90
    local cell = world.grid:at(x, z)
    assert(cell.walkway == site)
    local function separate(point, extra)
        assert(abs(x-point.x) > w + (point.w or 0)/2 + extra or abs(z-point.z) > d + (point.d or 0)/2 + extra,
            "Blocked approach at " .. site.name)
    end
    for _, lot in ipairs(Atlas.plots) do separate(lot, 0) end
    for _, target in pairs(Atlas.targets) do separate(target, 3) end
    local own, count = {}, 0
    for _, box in ipairs(site.solids) do
        assert(abs(x-box.x) + box.w/2 <= w and abs(z-box.z) + box.d/2 <= d)
        own[box] = true
    end
    world.grid:visit(x-w, z-d, x+w, z+d, function(tile)
        if tile.walkway then count = count + 1 end
        for _, door in ipairs(tile.doors) do separate(door, Game.reach) end
        for _, box in ipairs(tile.solids) do
            if not own[box] then separate(box, 0) end
        end
    end)
    assert(count == 1, "Duplicate walkway across tiles")
    for a = x-w, x+w, 0.5 do
        for b = z-d, z+d, 0.5 do
            assert(Lanes.nearest(a, b) > 3 and abs(world:height(a, b)) < 0.001)
            assert(not world.vehicles:blocked(a, b, Game.radius))
        end
    end
    return cell
end

-- Check actual submissions at each detail setting, including the night lights and the painted sign.
local function geometry(cell)
    local g, n, lights, sign = {}, 0, 0
    function g:box(x, y, z, w, h, d)
        assert(w > 0 and h > 0 and d > 0)
        n = n + 12
    end
    function g:triangle() n = n + 1 end
    function g:joint() n = n + 2 end
    function g:tube(x, y, z, a, b, c, base, tip, sides)
        assert((x-a)^2 + (y-b)^2 + (z-c)^2 > 0 and base > 0 and tip >= 0)
        n = n + sides*(tip == 0 and 2 or 4)
    end
    local previous = math.huge
    for detail = 0, 2 do
        n = 0
        Draw.tile(g, cell, detail)
        assert(n > 0 and n < previous, "Missing detail reduction")
        previous = n
    end
    function g:sign(text) sign = text end
    function g:light(x, y, z, radius, color, power)
        assert(y > 2 and power > 0 and radius > 0)
        lights = lights + 1
    end
    Draw.label({bold = g}, cell)
    Draw.lights(g, cell, 0)
    assert(sign == cell.walkway.sign and lights == 0)
    Draw.lights(g, cell, 1)
    assert(lights >= 3)
end

-- Use all four walking speeds near both guards. Pushing against the unmounted sill must stop the runner.
local function stairs(site, u, run, control)
    local p = Game.spawn(1, "Mira")
    p.x, p.z = Plan.point(site, u, -site.length-1)
    local move = {x = 0, z = site.facing, run = run, control = control}
    local function walk()
        for _ = 1, 1500 do
            local before = Levels.view(world, p.state.floor):height(p.x, p.z)
            Game.step(world, p, move, 1/60)
            local after = Levels.view(world, p.state.floor):height(p.x, p.z)
            assert(not p.state.lift and abs(after - before) < 0.075)
            local v = (p.z - site.z)*site.facing
            if p.speed == 0 or move.z ~= site.facing and v < -site.length-0.98 then return v, after end
        end
        error("Stair test did not reach either end")
    end
    local v, y = walk()
    assert(v > -0.85 and v < -0.3 and abs(y - site.height) < 0.001 and p.state.floor == Plan.level)
    move.z = -move.z
    v, y = walk()
    assert(v < -site.length and y == 0 and p.state.floor == 0)
end

for _, site in ipairs(Plan.sites) do
    geometry(footprint(site))
    for _, u in ipairs({0, site.half-0.39, 0.39-site.half}) do
        for _, run in ipairs({true, false}) do
            for _, control in ipairs({true, false}) do stairs(site, u, run, control) end
        end
    end
    for _, v in ipairs({-site.length+1, -site.deck-site.run-0.8, -site.deck-1, -site.deck/2}) do
        for side = -1, 1, 2 do
            local x, z = Plan.point(site, side*site.half, v)
            assert(deck:blocked(x, z, Game.radius), "Missing guard")
        end
    end
    local p = Game.spawn(2, "Emil")
    p.x, p.z = Plan.point(site, -site.half-1, -site.bay*2.5)
    world:move(p, (site.half+1)*site.facing, 0, Game.radius)
    assert(abs(p.x-site.x) < 1e-5, "Blocked underpass")
    for _ = 1, 90 do Game.step(world, p, {x = 0, z = site.facing, run = true}, 1/60) end
    assert(p.state.floor == 0 and not p.state.lift and not Game.interaction(world, p, {p}))
    local x, z = Plan.point(site, 0, Plan.ladder)
    assert(world:blocked(x, z, Game.radius), "Missing ladder collision")
    world.grid:prune({}, 0)
    assert(world:blocked(x, z, Game.radius), "Lost ladder at tile boundary")
end
