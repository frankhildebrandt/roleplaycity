-- Run from the repository root with LuaJIT. No island placements or client session required.
local originalPath = package.path
package.path = "./?.lua;./?/init.lua;" .. package.path
local Objects = require("engine.world.objects")
local World = require("engine.world")
local Seats = require("games.linden.seats")
local Visibility = require("engine.client.object_visibility")
package.path = originalPath

-- Placement envelopes are width, depth, height in metres and the maximum number of boxes.
local models = {
    {"rad_mint",     1.86, .63, 1.16, 2},
    {"rad_rot",      1.86, .63, 1.16, 2},
    {"radstaender",  2.36, .50,  .44, 1},
    {"rosen_rosa",   2.40, .85, 1.09, 1},
    {"rosen_rot",    2.40, .87, 1.09, 1},
    {"zaun",         2.40, .12,  .90, 1},
    {"bank",         1.94, .65,  .93, 1},
    {"bank_weiss",   1.92, .63,  .97, 1},
    {"blumenstand",  2.61, 1.72, 2.65, 4},
    {"marktstand",   2.61, 1.72, 2.65, 4},
    {"ortsplan",     1.65, .36, 2.18, 1},
    {"wegweiser",    1.65, .28, 2.53, 2},
    {"briefkasten",   .49, .37, 1.46, 1},
    {"reusen",       1.29, .82,  .98, 2},
    {"taukiste",      .92, .65,  .63, 1},
}

local function near(a, b)
    return math.abs(a - b) < 0.00001
end

local function bytes(path, glb)
    local file = assert(io.open(path, "rb"))
    if glb then assert(file:read(8) == "glTF\2\0\0\0", path) end
    local size = assert(file:seek("end"))
    file:close()
    return size
end

local function checkShape(shape, model, totals)
    local id, box = shape.id, shape.bounds
    local data = require("assets.objects." .. id .. ".manifest")
    assert(data.textures == 1 and #shape.levels == 3, id)
    assert(#shape.colliders >= 1 and #shape.colliders <= model[5], id)
    assert(near(box.y - box.h/2, 0), id)
    for i, size in ipairs({box.w, box.d, box.h}) do
        assert(math.abs(size - model[i+1]) < .02, id)
    end
    local previous = math.huge
    for i, level in ipairs(shape.levels) do
        assert(level.batches == 1 and level.triangles > 0 and level.triangles < previous, id)
        totals[i] = totals[i] + level.triangles
        previous = level.triangles
    end
    assert(previous <= 300, id)
    return bytes(shape.file, true) + bytes("assets/objects/" .. id .. "/manifest.lua")
end

local function point(item, x, z, y)
    return {x = item.x + x*item.c + z*item.s, z = item.z - x*item.s + z*item.c, y = y}
end

local function blocked(world, p)
    return world:blocked(p.x, p.z, .32)
end

-- Two people can sit side by side, keep independent return positions and get back up.
local function bench(world, item)
    local guests = {}
    for i, x in ipairs({-.46, .46}) do
        local player, target = point(item, x, .94), point(item, x, .0725)
        player.state, player.yaw = {}, 0
        guests[i] = player
        assert(not blocked(world, player))
        local seat = assert(Seats.nearest(world, player, guests))
        assert(seat.object == item and near(seat.x, target.x) and near(seat.z, target.z))
        assert(near(math.cos(seat.yaw - item.yaw), -1))
        Seats.sit(player, seat)
        assert(player.state.sitting and player.seatObject == item)
    end
    assert(not Seats.nearest(world, point(item, 0, .94), guests))
    for _, player in ipairs(guests) do
        local origin = player.standing
        assert(Seats.stand(player, world, guests, .32))
        assert(not player.state.sitting and not blocked(world, player))
        assert(near(player.x, origin.x) and near(player.z, origin.z))
    end
end

local function stall(world, item)
    for i = 4, 17 do assert(not blocked(world, point(item, 0, -.1*i))) end
    for _, x in ipairs({-1.10, 0, 1.10}) do assert(blocked(world, point(item, x, .43))) end
    for _, x in ipairs({-1.10, 1.10}) do assert(blocked(world, point(item, x, -.64))) end
    local ground = point(item, 0, -.41, .05)
    assert(world:trace(ground, point(item, 0, -.41, 2.08)) == 1)
    assert(world:trace(ground, point(item, 0, -.41, 3)) < 1)
end

local objects = Objects.new(48, function() return 0 end)
local seats = {{x = -.46, z = .0725}, {x = .46, z = .0725}}
local ids, totals, size, colliders = {}, {0, 0, 0}, 0, 0
for i, model in ipairs(models) do
    local name, id = model[1], "inselgut_" .. model[1]
    ids[i] = name
    local shape = objects:define(id, {seats = name:match("^bank") and seats})
    size = size + checkShape(shape, model, totals)
    colliders = colliders + #shape.colliders
    objects:place(id, {x = 24 + 6*(i - 7), z = 24, yaw = ({31, 90, 0})[1 + i%3]})
end

-- Build each arrangement before the first grid cell is populated and cached.
local parking = objects:group({x = 24, z = -24, yaw = 90})
local rack = parking:place("inselgut_radstaender", {})
for i, x in ipairs({-.78, 0, .78}) do
    local id = i == 2 and "inselgut_rad_mint" or "inselgut_rad_rot"
    local bike = parking:place(id, {x = x, z = .86, yaw = 90})
    local hub, slot = point(bike, .555, 0), point(rack, x, .305)
    assert(near(hub.x, slot.x) and near(hub.z, slot.z))
end
local edge = objects:group({x = -24, z = -24, yaw = 31})
edge:row("inselgut_zaun", {x = -1.2, dx = 2.4, count = 2})
edge:place("inselgut_rosen_rosa", {x = -1.2, z = 2})
edge:place("inselgut_rosen_rot", {x = 1.2, z = 2})

local world = World.new({size = objects.size, extent = 4, clearance = 2.08, objects = objects,
    generate = function(cell)
        cell.seats = {}
        objects:populate(cell)
    end,
})
local view = {detail = 2, range = 2, levels = {}}
for index = 1, #models do
    local item = objects.all[index]
    local id = item.shape.id
    assert(blocked(world, item) and not blocked(world, point(item, 0, 1.5)), id)
    assert(world:trace(point(item, 0, 1.5, .25), point(item, 0, -1.5, .25)) < 1, id)
    for i, distance in ipairs({6, 28, 65}) do
        local camera = {eye = {x = item.cx, z = item.cz + distance}}
        assert(Visibility.level(view, item, camera, 0, -1) == i-1, id)
    end
    if item.shape.seats then bench(world, item) end
    if id:match("stand$") then stall(world, item) end
end
for _, x in ipairs({-.78, 0, .78}) do
    assert(blocked(world, point(rack, x, 1.37)))
    assert(not blocked(world, point(rack, x, 2.2)))
end
assert(blocked(world, edge) and blocked(world, point(edge, 0, 2)))
assert(not blocked(world, point(edge, 0, 1)))

assert(size < 7000000, "Inselgut package is over 7 MB")
print(("Inselgut: %d models, %d bytes, %d colliders, LODs %d/%d/%d"):format(
    #ids, size, colliders, totals[1], totals[2], totals[3]))
return ids
