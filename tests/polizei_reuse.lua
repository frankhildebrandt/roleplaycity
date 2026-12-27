-- Two stations on the same raised site share geometry but keep seats and doors independent.
local Objects = require("engine.world.objects")
local World = require("engine.world")
local Demo = require("games.polizei")
local station = require("games.linden.placements.polizei")
local Doors = require("games.linden.placements.polizei.tueren")
local Floors = require("games.linden.placements.polizei.etagen")
local Storeys = require("tests.polizei_levels")
local Conference = require("tests.polizei_conference")

return function()
    local function height() return 19.375 end
    local function blocked() return false end
    local objects = Objects.new(48, height)
    Doors.enable(objects, 6)
    local first = station(objects, "stadt", {x = -28.35, z = 23.95, yaw = 73})
    local second = station(objects, "stadt", {x = 19.50, z = 24.05, yaw = -32})
    local world = World.new({size = 48, extent = 6, clearance = Demo.layout.clearance,
        terrain = {height = height, blocked = blocked}, objects = objects,
        generate = function(cell)
            cell.seats, cell.shops = {}, {}
            objects:populate(cell)
        end})
    assert(#objects.polizeiFloors[1].breaks == 4)
    for _, site in ipairs({first, second}) do
        Storeys.stairs(world, site, true)
        Conference.test(world, site)
    end
    local doors = objects.polizeiDoors
    assert(#doors == 12 and doors[4].object.shape == doors[10].object.shape)
    Doors.connect(world)
    local player = Demo.spawn(1, "Nora")
    player.x = doors[10].x + .88*doors[10].sin
    player.z = doors[10].z + .88*doors[10].cos
    assert(Demo.action(world, player, {player}, "use"))
    Doors.display(world)
    assert(doors[4].object.x == doors[4].x and doors[10].object.x ~= doors[10].x)
    local ids = {}
    local function collect(id) ids[#ids+1] = id end
    world:openDoorsNear(first, 20, collect)
    assert(#ids == 0)
    world:openDoorsNear(second, 20, collect)
    assert(#ids == 1 and ids[1] == doors[10].id)
    assert(not world:blocked(doors[10].x, doors[10].z, Demo.radius))
    assert(world:blocked(doors[4].x, doors[4].z, Demo.radius))
    assert(not Floors.locate(objects, 0, 0))
    print("PASS independent copies, rotated on a raised platform")
end
