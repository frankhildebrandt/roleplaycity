-- luajit tests/polizei.lua, from the project root.
package.path = "./?.lua;./?/init.lua"
local Game = require("games.linden")
local Demo = require("games.polizei")
local Objects = require("engine.world.objects")
local World = require("engine.world")
local Placement = require("games.linden.workshop.placement")
local station = require("games.linden.placements.polizei")
local Walk = require("tests.polizei_walk")
local Custody = require("tests.polizei_custody")
local Storeys = require("tests.polizei_levels")
local Doors = require("games.linden.placements.polizei.tueren")

local plans = {
    stadt = {shell = "polizei_stadtwache", half = 8, depth = 11.2, seats = 15, door = {0, 0, 2.38, 2.60},
             back = {3.08, -11.2, 1.76, 2.42}},
    land = {shell = "polizei_landwache", half = 5.3, depth = 8.35, seats = 5, door = {-1.45, 0, 2.08, 2.45}},
    posten = {shell = "polizei_miniposten", half = 3.2, depth = 5.7, seats = 3, door = {-1.38, 0, 1.86, 2.43}},
}

local function testSite(name, plan, origin, interactive)
    local objects = Objects.new(48, function() return 0 end)
    if interactive then Doors.enable(objects, 5) end
    objects:define("polizei_drehstuhl", {})
    local site = station(objects, name, origin)
    local world = World.new({size = 48, extent = 5, clearance = Game.layout.clearance, objects = objects,
        generate = function(cell)
            cell.seats, cell.shops = {}, {}
            objects:populate(cell)
        end})
    assert(objects.all[1].shape.id == plan.shell)
    Walk.perimeter(world, site, plan)
    Walk.door(world, site, unpack(plan.door))
    if name == "stadt" then
        for _, x in ipairs({-2.87, 4.52}) do Walk.door(world, site, x, -6.05, 1.76, 2.42) end
        Walk.door(world, site, unpack(plan.back))
        Storeys.stairs(world, site, interactive)
        Storeys.rooms(world, site)
        Custody.perimeter(world, site)
        if interactive then return Custody.exercise(world, site) end
        Custody.openings(world, site)
    end
    local queue = Walk.from(world, site, plan.door[1], plan.back and 18)
    local used, seats = {}, 0
    for _, item in ipairs(objects.all) do
        local id = item.shape.id
        used[id] = true
        if item.y == 0 then seats = seats + #(item.shape.seats or {}) end
        assert(item.shape == objects.library[id] and item.shape.levels and #item.shape.levels == 3)
        if item.y == 0 and id ~= plan.shell and id ~= "polizei_zellentrakt" and #item.shape.colliders > 0 then
            assert(world:blocked(item.x, item.z, Game.radius), id)
        end
        if id == "polizei_gewahrsam" or id == "polizei_fussmatte" or id == "polizei_ausgang" then
            local x, z = item.x-site.x, item.z-site.z
            if x*site.c - z*site.s > 7 then
                assert(math.abs(x*site.s + z*site.c + 12.5) < .001)
            else
                Walk.threshold(site, item, x*x + z*z > 100 and plan.back[1] or plan.door[1])
            end
        elseif item.y == 0 and id == "polizei_schalter" then
            Walk.access(queue, item, 0.91)
            Walk.access(queue, item, -0.91)
        elseif item.y == 0 and (id == "polizei_schliessfach" or id == "polizei_regal") then
            Walk.access(queue, item, 0.83)
        end
    end
    for _, id in ipairs({"schalter", "wartebank", "drehstuhl", "schreibtisch", "schliessfach",
                         "funkgeraet", "akten", "revierkarte", "stele", "ausgang", "fussmatte"}) do
        assert(used["polizei_" .. id], "Missing " .. id)
    end
    assert(seats == plan.seats)
    assert((used.polizei_zellentrakt or false) == (name == "stadt"))
    Walk.seats(world, queue, plan.seats)
end

for name, plan in pairs(plans) do
    for _, yaw in ipairs({0, 37, 90, -123}) do
        local origin = {x = 23.91, z = -23.73, yaw = yaw}
        testSite(name, plan, origin)
        if name == "stadt" then testSite(name, plan, origin, true) end
    end
    print(("PASS %s, four rotations, %d seats"):format(name, plan.seats + (name == "stadt" and 27 or 0)))
end

require("tests.polizei_reuse")()
local world = World.new(Demo.layout)
local objects = world.objects
Walk.reception(Demo)
assert(Game.layout.objects ~= objects)
assert(Game.layout.objects.library.polizei_stadtwache ~= objects.library.polizei_stadtwache)
assert(#Game.layout.objects.polizeiDoors == 6 and #objects.polizeiDoors == 6)
for id = 1, Demo.capacity do
    local player = Demo.spawn(id, "Test")
    assert(not world:blocked(player.x, player.z, Game.radius))
    player.state.floor, player.state.wave, player.state.device = id % 5, 2, 3
    local code = Demo.state.encode(player.state)
    assert(#code <= require("engine.protocol").stateLimit and Demo.state.decode(code).floor == player.state.floor)
    assert(not Demo.state.decode("___" .. code:sub(4)))
    assert(not Demo.action(world, player, {player}, "travel:invalid") and player.state.floor == id % 5)
    assert(Demo.action(world, player, {player}, "travel:B05"))
    assert(player.state.floor == 0)
end
for _, item in ipairs(objects.all) do
    if item.shape.id:match("^polizei_") then
        local issue = Placement.check(world, item, item)
        assert(not issue, item.shape.id .. ": " .. tostring(issue))
        assert(item.shape == objects.library[item.shape.id])
    end
end
for name, plan in pairs(plans) do
    local site = objects:group(Demo.sites[name])
    Walk.approach(world, site, plan.door[1])
    Walk.door(world, site, unpack(plan.door))
    if name == "stadt" then
        Custody.exercise(world, site)
        Storeys.stairs(world, site, true)
        Storeys.rooms(world, site)
    else
        Walk.seats(world, Walk.from(world, site, plan.door[1]), plan.seats)
    end
end
print("PASS demo, clear approaches, no collider overlap, seats and model reuse")
