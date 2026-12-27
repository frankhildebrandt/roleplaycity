local Game = require("games.linden")
local Atlas = require("games.linden.island.atlas")
local Corners = require("games.linden.island.corners")
local Lanes = require("games.linden.island.lanes")
local Scenery = require("games.linden.scenery.corners")
local World = require("engine.world")
local world = World.new(Game.layout.withObjects(require("games.linden.placements")({})))

local function walk(player, x, z)
    world:move(player, x - player.x, z - player.z, Game.radius)
    assert(math.abs(player.x - x) + math.abs(player.z - z) < 0.001,
           ("Blocked on the way to %.2f / %.2f"):format(x, z))
end

-- Check the whole yard, including the space between solid props.
local function footprint(site, cell)
    assert(math.abs(site.x - cell.x) + 8 < 24 and math.abs(site.z - cell.z) + 6 < 24)
    for _, lot in ipairs(Atlas.plots) do
        assert(math.abs(site.x - lot.x) > lot.w/2 + 8 or math.abs(site.z - lot.z) > lot.d/2 + 6,
               "Occupied plot " .. lot.id)
    end
    for x = site.x - 7, site.x + 7 do
        for z = site.z - 5, site.z + 5 do
            assert(Lanes.nearest(x, z) > 2 and not Game.layout.terrain.blocked(x, z))
            assert(not Corners.clear(x, z, 0), "Unprotected clearing at " .. site.id)
        end
    end
    local own = {}
    for _, box in ipairs(site.solids) do
        for other in pairs(own) do
            assert(math.abs(box.x - other.x) >= (box.w + other.w)/2 - 0.001 or
                   math.abs(box.z - other.z) >= (box.d + other.d)/2 - 0.001 or
                   box.y >= other.y + other.h - 0.001 or other.y >= box.y + box.h - 0.001,
                   "Overlapping solids at " .. site.id)
        end
        own[box] = true
        assert(math.abs(box.x - site.x) + box.w/2 < 7 and math.abs(box.z - site.z) + box.d/2 < 5)
        local y = world:height(box.x, box.z)
        if box.y < y + world.clearance then
            assert(box.y <= y and box.y + box.h > y, "Floating or buried object")
            assert(world:blocked(box.x, box.z, Game.radius), "Missing collision at " .. site.id)
        else
            local bottom, top = {x = box.x, y = box.y-0.5, z = box.z}, {x = box.x, y = box.y+0.5, z = box.z}
            assert(math.abs(world:trace(bottom, top) - 0.5) < 0.001, "Camera passed through overhead structure")
        end
    end
    for _, box in ipairs(cell.solids) do
        assert(own[box] or math.abs(box.x - site.x) > 7 + box.w/2 or math.abs(box.z - site.z) > 5 + box.d/2,
               "Foreign footprint in " .. site.id)
    end
end

-- Fill the arrival area first so every walk starts from a different position.
local function arrivals(site)
    local players = {}
    for id = 1, Game.capacity do
        local player = Game.spawn(id, "Gast")
        assert(Game.action(world, player, players, "travel:" .. site.from))
        players[id] = player
    end
    for _, player in ipairs(players) do
        walk(player, site.x, site.z + 5)
        walk(player, site.x, site.z)
    end
    return {players[1], players[2], players[3]}
end

-- Share the bench, reload the tile and walk back.
local function visit(site, cell)
    local party, stop = arrivals(site), Atlas.targets[site.from]
    assert((site.x - stop.x)^2 + (site.z + 5 - stop.z)^2 < 60^2)
    for i, player in ipairs(party) do
        local seat = cell.seats[math.min(i, 2)]
        walk(player, seat.x, seat.z + 1)
        if i <= 2 then
            assert(Game.action(world, player, party, "use") and player.state.sitting)
            assert(player.x == seat.x and player.z == seat.z and player.yaw == math.pi)
        else
            assert(not Game.action(world, player, party, "use"), "Occupied seat offered twice")
        end
    end
    world.grid:prune({}, 0)
    for _, player in ipairs(party) do
        if player.state.sitting then assert(Game.action(world, player, party, "use")) end
        assert(not world:blocked(player.x, player.z, Game.radius))
        walk(player, site.x, site.z)
        walk(player, site.x, site.z + 5)
        walk(player, stop.x, stop.z)
    end
    for dx = -1, 1 do
        for dz = -1, 1 do assert(not world:blocked(site.x + dx, site.z + dz, Game.radius)) end
    end
end

-- Keep the landmark height across LODs while reducing the submitted triangles.
local function render(cell, site)
    local count, top, previous, lights, sign = 0, 0, math.huge, 0
    local g, height = {}, site.y
    for _, box in ipairs(site.solids) do height = math.max(height, box.y + box.h) end
    function g:box(x, y, z, w, h, d)
        assert(w > 0 and h > 0 and d > 0)
        top, count = math.max(top, y + h/2), count + 12
    end
    function g:plant() end
    function g:still() end
    function g:triangle() count = count + 1 end
    function g:oval(x, y, z, w, h, d, sides) count = count + 2*sides*(math.floor(sides/2)-1) end
    function g:tube(x, y, z, u, v, w, base, tip, sides)
        assert((x-u)^2 + (y-v)^2 + (z-w)^2 > 0 and base > 0 and tip >= 0)
        top = math.max(top, y, v)
        count = count + sides*(tip == 0 and 2 or 4)
    end
    for detail = 0, 2 do
        count, top = 0, -math.huge
        Scenery.draw(g, cell, detail)
        assert(math.abs(top - height) < 0.05, "Lost landmark silhouette at " .. site.id)
        assert(count > 0 and count < previous, "Missing detail reduction at " .. site.id)
        previous = count
    end
    function g:sign(text) sign = text end
    function g:light(x, y, z, radius, color, power)
        assert(y > site.y and (x-site.x)^2 + (z-site.z)^2 < radius^2 and power > 0)
        assert(math.abs(x - cell.x) + 12 < 24 and math.abs(z - cell.z) + 12 < 24, "Light cut off at tile edge")
        lights = lights + 1
    end
    Scenery.label({bold = g}, cell)
    Scenery.lights(g, cell, site, {lamps = 0})
    assert(lights == 0 and sign and #sign > 0)
    Scenery.lights(g, cell, site, {lamps = 1})
    assert(lights == 1)
end

assert(#Atlas.plots == 8 and #Corners.sites >= 3)
for _, site in ipairs(Corners.sites) do
    local cell = world.grid:at(site.x, site.z)
    assert(cell.corner == site, "Missing yard " .. site.id)
    footprint(site, cell)
    visit(site, cell)
    render(cell, site)
end
