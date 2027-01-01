local World = require("engine.world")
local Objects = require("engine.world.objects")
local Game = require("games.linden")
local Levels = require("games.linden.levels")
local Beds = require("games.linden.rest.beds")
local Rest = require("games.linden.rest")
local access = require("tests.rest_access")
local world = World.new(Game.layout)
local player, guest = Game.spawn(1, "Nora"), Game.spawn(2, "Emil")
local players = {player, guest}

local function close(a, b)
    return math.abs(a - b) < 0.0001
end

local function approach(bed, x, z)
    player.x, player.z = bed:point(x, z)
    player.yaw = math.atan2(player.x - bed.x, player.z - bed.z)
end

-- Check the actual island furniture, including the rotated couch and both pillows of a double.
local expected = {
    krankenhaus_liege = 9, strand_liege = 26, krankenhaus_bett = 25, motel_doppelbett = 20, motel_einzelbett = 21,
    eigenheim_kojenbett = 25, eigenheim_sprossenbett = 2, eigenheim_polsterbett = 3, suedkap_sonnenliege = 34,
}
local sideEntries = {motel_einzelbett=0,eigenheim_kojenbett=0}
for id, bed in ipairs(Beds.list(world)) do
    local model = bed.item.shape.id
    local floor, edge, beside = access(world, bed)
    player.state.floor, guest.state.floor = floor, floor
    local layer = Levels.view(world, floor)
    if beside then
        sideEntries[model] = sideEntries[model] + 1
    end
    expected[model] = expected[model] - 1
    if model:match("^eigenheim_") then
        assert(close(bed.y - bed.item.y, 0.55) and close(bed.halfLength, 1.07))
        assert(bed.pillow == (model == "eigenheim_kojenbett" and 0 or 0.43))
    end
    assert(id == bed.id and Rest.get(world, id) == bed)
    assert(layer:blocked(bed.x, bed.z, Game.radius))
    for side = -1, 1, 2 do
        approach(bed, edge(side * 0.12))
        local action, selected = Game.interaction(world, player, players)
        assert(action == "rest" and selected == bed, model)
        local x, z, yaw, look = player.x, player.z, player.yaw, player.state.look
        player.speed, player.move = 3.25, {x = 1, z = 0}
        assert(Rest.nearest(world, player, players) == bed)
        assert(Rest.use(world, player, players) and player.state.bed == id)
        local state = assert(Game.state.decode(Game.state.encode(player.state)))
        assert(state.bed == id and not state.sitting and state.look == look)
        local u, v = bed:localPoint(player)
        assert(close(u, side * bed.pillow) and close(v, 0))
        assert(close(math.cos(player.yaw - bed.item.yaw), -1))
        assert(player.speed == 0 and not player.move and player.state.look == look)
        assert(player.standing.x == x and player.standing.z == z and player.standing.yaw == yaw)
        guest.x, guest.z = bed:point(edge(-side * 0.12))
        assert(not Rest.use(world, guest, players), "Claimed the same bed twice")
        guest.x, guest.z = 0, 0
        local record = assert(Game.profile.encode(player))
        local returning = Game.spawn(3, "Nora")
        assert(Game.profile.restore(world, returning, {}, record, Game.radius))
        assert(not returning.state.bed and not returning.state.sitting and not returning.standing)
        assert(returning.state.floor == floor)
        assert(returning.x == x and returning.z == z and returning.yaw == yaw)
        guest.x, guest.z = x, z
        assert(Game.profile.restore(world, returning, {guest}, record, Game.radius))
        assert((returning.x - x)^2 + (returning.z - z)^2 >= (2 * Game.radius)^2)
        assert(returning.state.floor == floor and not layer:blocked(returning.x, returning.z, Game.radius))
        guest.x, guest.z = 0, 0
        assert(Rest.use(world, player, players) and not player.state.bed and not player.standing)
        assert(player.x == x and player.z == z and player.yaw == yaw, "Lost approach position")
    end
    for side = -1, 1 do
        approach(bed, edge(side * 0.12))
        guest.x, guest.z = player.x, player.z
        assert(Rest.use(world, player, players))
        assert(Rest.use(world, player, players), "No alternative exit " .. id)
        assert(not layer:blocked(player.x, player.z, Game.radius))
        assert((player.x - guest.x)^2 + (player.z - guest.z)^2 >= (2 * Game.radius)^2)
        guest.x, guest.z = 0, 0
    end
end
assert(sideEntries.motel_einzelbett == 10 and sideEntries.eigenheim_kojenbett == 16)
player.state.floor, guest.state.floor = 0, 0
for _, count in pairs(expected) do assert(count == 0) end

local bed = Rest.get(world, 1)
approach(bed, 0, bed.halfLength + 0.45)
local conflicts = {floor = 1, lift = 0.1, sitting = true, car = 1, device = 2, wave = 1, ragdoll = true,
                   carry = 1, activity = 3}
for field, value in pairs(conflicts) do
    local previous = player.state[field]
    player.state[field] = value
    assert(not Rest.use(world, player, players) and not player.standing, field)
    player.state[field] = previous
end

-- A failed exit keeps the claim and the original return pose. Leaving the server frees it.
assert(Rest.use(world, player, players))
local origin = player.standing
world.blocked = function() return true end
assert(not Rest.use(world, player, players) and player.standing == origin and player.state.bed == bed.id)
world.blocked = nil
guest.x, guest.z = origin.x, origin.z
assert(Rest.use(world, guest, {guest}) and guest.state.bed == bed.id)
assert(Rest.use(world, guest, {guest}))
assert(Rest.use(world, player, {player}))

-- A nearby bed is still usable. Its occupant's original return point remains reserved.
local firstWard, secondWard = Rest.get(world, 2), Rest.get(world, 3)
approach(firstWard, 0, firstWard.halfLength + 0.45)
guest.x, guest.z = secondWard:point(0, secondWard.halfLength + 0.45)
assert(Rest.use(world, player, players) and Rest.use(world, guest, players))
assert(player.state.bed == firstWard.id and guest.state.bed == secondWard.id)
assert(Rest.use(world, guest, players))
guest.standing, guest.state.sitting = player.standing, true
assert(Rest.use(world, player, players))
assert((player.x - guest.standing.x)^2 + (player.z - guest.standing.z)^2 >= (2 * Game.radius)^2)
guest.standing, guest.state.sitting = nil, false

-- Rebuild the same placements independently on either side of a streaming boundary.
local function roomWith(objects,extent)
    return World.new({objects = objects, size = 48, extent = extent, generate = function(cell)
        cell.seats = {}
        objects:populate(cell)
    end})
end

-- A pair of stacked beds on project floors shares neither access nor occupancy.
do
    local site = require("games.linden.klint.hospital.site")
    local objects = Objects.new(48, function() return 0 end)
    local ward = objects:group({x=site.x+5,z=site.z+6})
    for floor=3,4 do ward:place("krankenhaus_bett",{lift=site.base(floor)}) end
    local stacked = roomWith(objects,world.grid.extent)
    local visitors = {Game.spawn(1,"Nora"),Game.spawn(2,"Emil")}
    for i,p in ipairs(visitors) do
        local b = Rest.get(stacked,i)
        p.x,p.z = b:point(0,b.halfLength+0.45)
        p.state.floor = i+2
        assert(Rest.use(stacked,p,visitors) and p.state.bed==b.id)
    end
    for _,p in ipairs(visitors) do assert(Rest.use(stacked,p,visitors) and not p.state.bed) end
end

local function fixture(yaw, partition)
    local objects = Objects.new(48, function() return 0 end)
    local group = objects:group({x = 23.8, z = -24.1, yaw = yaw})
    group:place("krankenhaus_bett", {lift = 0.017})
    if partition then group:place("krankenhaus_trennwand", {x = 0.72, yaw = 90}) end
    group:place("motel_einzelbett", {x = -4, yaw = -90})
    return roomWith(objects,3)
end

for _, yaw in ipairs({-118, 0, 37, 90, 275}) do
    local clear, screened = fixture(yaw), fixture(yaw, true)
    local first = Rest.get(clear, 1)
    approach(first, 1.26, 0)
    assert(not screened:blocked(player.x, player.z, Game.radius), "Bad wall fixture")
    assert(not Rest.use(screened, player, players), "Used bed through a privacy screen")
    assert(Rest.use(clear, player, players) and player.state.bed == 1)
    assert(Rest.use(screened, player, players))
    assert(first:localPoint(player) < 0.72, "Stood up behind the screen")
    screened.grid:prune({}, 0)
    assert(Rest.get(clear, 2).x == Rest.get(screened, 2).x)
    approach(first, 0, first.halfLength + 1.1)
    assert(not Rest.use(clear, player, players), "Bed out of reach")
end

-- A seated visitor's shins can obstruct an exit even when the two centres are far enough apart.
local room = fixture(0, false)
local ward = Rest.get(room, 1)
approach(ward, 1, 0)
assert(Rest.use(room, player, players))
guest.x, guest.z, guest.yaw = player.standing.x + 0.8, player.standing.z, math.pi / 2
guest.state.sitting = true
room.occupants = require("engine.world.occupants").new(Game.radius)
room.occupants:begin(players, function() return 0 end)
assert(room.occupants:occupied(player, player.standing.x, player.standing.z, 0))
assert(Rest.use(room, player, players) and not room.occupants:occupied(player, player.x, player.z, 0))

-- A vehicle parked during the rest also invalidates the original approach.
room.occupants = nil
approach(ward, 1, 0)
assert(Rest.use(room, player, {player}))
room.vehicles = require("games.linden.vehicles").new(room)
room.vehicles.list = {{x = ward.x + 1.8, y = 0, z = ward.z, yaw = 0}}
assert(room.vehicles:blocked(player.standing.x, player.standing.z, Game.radius))
assert(Rest.use(room, player, {player}) and not room.vehicles:blocked(player.x, player.z, Game.radius))

if Rig then require("tests.rest_pose") end
