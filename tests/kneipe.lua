-- Run via python3 examples/kneipe/run.py --test, or luajit tests/kneipe.lua from the repository root.
package.path = package.path .. ";./?/init.lua"
local Game = require("games.linden")
local Objects = require("engine.world.objects")
local World = require("engine.world")
local pub = require("games.linden.placements.kneipe")
local visitAnnex = require("tests.kneipe_anbau")
local radius = Game.radius
local ground = {height = function() return 2.75 end, blocked = function() return false end}
local props = Objects.new(48, ground.height)
local first, second = {x = 0, z = 0}, {x = 24.3, z = -23.7, yaw = 37}

-- The workshop may already have discovered a model without registering the Lua interaction.
props:define("kneipe_barhocker", {})
props:define("polizei_drehstuhl", {})
props:define("polizei_wc", {})
local light = pub(props, first)
local count = #props.all
local rotatedLight = pub(props, second)
assert(#props.all == 2 * count)

local function room(objects)
    return World.new({
        size = objects.size, extent = 4, clearance = Game.layout.clearance, terrain = ground, objects = objects,
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
end

local function close(a, b)
    return math.abs(a-b) < 0.0001
end

local function transform(origin)
    local angle = math.rad(origin.yaw or 0)
    local c, s = math.cos(angle), math.sin(angle)
    return function(x, z) return origin.x + c*x + s*z, origin.z - s*x + c*z end
end

local rotate = transform(second)
local models, boxes, own = {}, 0, 0
for i = 1, count do
    local a, b = props.all[i], props.all[i+count]
    local x, z = rotate(a.x, a.z)
    assert(a.shape == b.shape)
    assert(close(x, b.x) and close(z, b.z) and close(a.y, b.y) and close(a.yaw + math.rad(second.yaw), b.yaw))
    local id = a.shape.id
    if not models[id] then
        local levels = a.shape.levels
        assert(#levels == 3 and levels[1].triangles > levels[2].triangles
               and levels[2].triangles > levels[3].triangles, id)
        if id:match("^kneipe_") then
            own = own + 1
            local glass = id == "kneipe_pils" or id == "kneipe_wasserglas" or id == "kneipe_wasserglas_benutzt"
            local batches = glass and 2 or 1
            for _, level in ipairs(levels) do assert(level.batches == batches, id) end
        end
    end
    models[id] = (models[id] or 0) + 1
    boxes = boxes + #a.shape.colliders
end
assert(own == 47 and count == 203 and boxes == 54)
assert(models.kneipe_haus == 1 and models.kneipe_regal == 2 and models.kneipe_barhocker == 7)
assert(models.kneipe_anbau == 1 and models.kneipe_tuer == 3 and models.kneipe_wc_schild == 2)
assert(models.restaurant_schiebetuer == 2 and #props.slidingDoors == 4)
assert(models.polizei_drehstuhl == 1 and models.polizei_wc == 1 and models.polizei_ordner == 21)
assert(models.kneipe_kaigold > 10 and models.kneipe_sanddorn > 10)
assert(models.kneipe_flaschenoeffner == 1 and models.kneipe_kronkorken == 2)
assert(models.kneipe_bon == 1 and models.kneipe_wasserglas_benutzt == 1)

-- Check the free strip beside the clean glasses and the last guest's coaster, including yaw.
local bar = {left = 0.91, back = -7.11, front = -6.57, height = 1.056}
local ledge = {left = 1.26, back = -6.57, front = -6.21, height = 0.810}
local surfaces = {kneipe_flaschenoeffner = bar, kneipe_kronkorken = bar,
                  kneipe_bon = ledge, kneipe_wasserglas_benutzt = ledge}
local pieces = {}
for i = 1, count do
    local item = props.all[i]
    local id = item.shape.id
    local top = surfaces[id]
    if top then
        local b = Objects.volume(item, item.shape.bounds)
        assert(#item.shape.colliders == 0 and item.scale == 1, id)
        assert(close(b.y, ground.height() + top.height), id)
        assert(b.x - b.rx > top.left and b.x + b.rx < 1.95, id)
        assert(b.z - b.rz > top.back and b.z + b.rz < top.front, id)
        for _, other in ipairs(pieces) do
            assert(math.abs(b.x - other.x) > b.rx + other.rx or math.abs(b.z - other.z) > b.rz + other.rz,
                   id .. " overlaps " .. other.object.shape.id)
        end
        pieces[#pieces + 1] = b
    end
end

for _, id in ipairs({"pils", "kaigold", "dartscheibe", "teppich", "haengelampe", "wurflinie", "zapfanlage",
                     "dienstplan", "bueroschild", "wc_schild", "seifenspender", "reservierungsbuch"}) do
    assert(#props.library["kneipe_" .. id].colliders == 0, id)
end

local function lamps(draw)
    local result = {}
    function result:light(x, y, z, range, color, power)
        assert(range > 0 and power > 0 and color > 0)
        self[#self+1] = {x = x, y = y, z = z}
    end
    draw(result)
    assert(#result == 13)
    return result
end
local near, turned = lamps(light), lamps(rotatedLight)
for i, lamp in ipairs(near) do
    local x, z = rotate(lamp.x, lamp.z)
    assert(close(x, turned[i].x) and close(z, turned[i].z) and close(lamp.y, turned[i].y))
end

local approaches = {
    -- Approach point, seat point and local avatar yaw in degrees.
    {-2.95, -4.95, -2.95, -5.812, 0}, {-1.55, -4.95, -1.55, -5.812, 0},
    {-0.15, -4.95, -0.15, -5.812, 0}, {1.25, -4.95, 1.25, -5.812, 0},
    {4.19, -7.56, 3.288, -7.56, 90},
    {-5.09, -2.16, -4.342, -2.16, -90}, {-1.88, -2.16, -2.618, -2.16, 90},
    {2, -3.16, 3.03, -3.087, 180}, {5, -3.16, 3.97, -3.087, 180},
    {2, -1.16, 3.03, -1.233, 0}, {5, -1.16, 3.97, -1.233, 0},
}

local function visit(world, origin)
    local point = transform(origin)
    local function blocked(x, z)
        local u, v = point(x, z)
        return world:blocked(u, v, radius)
    end
    local function trace(x, z, y, endZ)
        local u, v = point(x, z)
        local a, b = point(x, endZ)
        local h = world:height(u, v) + y
        return world:trace({x = u, y = h, z = v}, {x = a, y = h, z = b})
    end
    for _, x in ipairs({-0.5, 0, 0.5}) do
        assert(trace(x, 1, 1.64, -1) == 1 and trace(x, 1, 2.52, -1) < 1)
    end
    assert(trace(-4.48, -11, 1.64, -9) == 1 and trace(-4.48, -11, 2.52, -9) < 1)
    assert(trace(3.21, 1, 1.64, -1) < 1 and blocked(3.21, 0))
    assert(blocked(5.8, -2) and blocked(-5.8, -4.8) and blocked(0, -9.6))
    assert(blocked(0, -6.66) and blocked(2.4, -7.56) and blocked(1.05, -9.16))
    assert(blocked(3.5, -2.16) and blocked(-3.48, -2.16) and blocked(-5.27, 0.687))
    assert(blocked(1.017, -0.77) and not blocked(-3.159, -4.8))
    assert(blocked(-1.96, -12.9) and blocked(-2.7, -13.83) and blocked(-4.876, -13.948))
    assert(blocked(-0.88, -13.95) and blocked(1.404, -13.704) and blocked(1.404, -12.764))
    assert(blocked(3.24, -12.87) and blocked(-4.06, -12.28) and blocked(-2.74, -11.45))

    local function walk(p, x, z)
        local u, v = point(x, z)
        local dx, dz = u - p.x, v - p.z
        world:move(p, dx, dz, radius)
        assert(close(p.x, u) and close(p.z, v),
               ("Blocked route at %.2f / %.2f (step %.2f / %.2f)"):format(x, z, dx, dz))
    end
    local visitor = Game.spawn(1, "Nora")
    visitor.x, visitor.z = point(0, 2.5)
    walk(visitor, 0, -4.15)
    walk(visitor, -4.48, -4.15)
    walk(visitor, -4.48, -10.54)
    visitAnnex(world, point, visitor, walk)
    walk(visitor, -4.48, -8.46)
    walk(visitor, 4.44, -8.46)
    walk(visitor, 4.44, -4.15)
    walk(visitor, 0, -4.15)
    walk(visitor, 0, 2.5)

    local players = {}
    for id, a in ipairs(approaches) do
        local guest = Game.spawn(id, "Gast" .. id)
        players[id] = guest
        guest.x, guest.z = point(0, 2.5)
        walk(guest, 0, -4.15)
        walk(guest, a[1], -4.15)
        walk(guest, a[1], a[2])
        local x, z = point(a[3], a[4])
        local yaw = math.rad((origin.yaw or 0) + a[5])
        assert(Game.interaction(world, guest, players) == "sit")
        assert(Game.action(world, guest, players, "use") and guest.state.sitting)
        Game.step(world, guest, {x = 1, z = 1, run = true}, 1/60)
        assert(close(guest.x, x) and close(guest.z, z) and guest.speed == 0, "Wrong seat " .. id)
        assert(close(math.cos(guest.yaw - yaw), 1), "Wrong heading " .. id)
    end
    local extra = Game.spawn(12, "Gast")
    extra.x, extra.z = point(-1.55, -4.95)
    assert(not Game.action(world, extra, players, "use"), "Seat occupied twice")
    for id, guest in ipairs(players) do
        assert(Game.action(world, guest, players, "use") and not guest.state.sitting)
        local x, z = point(approaches[id][1], approaches[id][2])
        assert(close(guest.x, x) and close(guest.z, z) and not world:blocked(x, z, radius))
    end
end

local world = room(props)
visit(world, first)
visit(world, second)

-- A turn changes both cell membership and the order in which the game resolves a diagonal step.
for yaw = 0, 359 do
    local objects = Objects.new(48, ground.height)
    local origin = {x = second.x, z = second.z, yaw = yaw}
    pub(objects, origin)
    local ok, message = pcall(visit, room(objects), origin)
    if not ok then error(("At %d degrees: %s"):format(yaw, message)) end
end

-- A loose stool and bench work without ever instantiating the pub.
local furniture = Objects.new(48, ground.height)
local register = require("games.linden.placements.seating")
for _ = 1, 2 do register(furniture, {"kneipe_barhocker", "kneipe_polsterbank"}) end
furniture:place("kneipe_barhocker", {x = 0, z = 0, yaw = 90})
furniture:place("kneipe_polsterbank", {x = 0, z = 4})
local workshop = room(furniture)
assert(#workshop.grid:at(0, 0).seats == 3)
local p = Game.spawn(1, "Mira")
p.x, p.z = 0.94, 0
assert(Game.action(workshop, p, {p}, "use") and close(p.x, 0.052) and close(p.yaw, -math.pi/2))
assert(Game.action(workshop, p, {p}, "use") and close(p.x, 0.94))
print(("PASS Kuttermond: %d pub models, %d instances, %d boxes, both entrances, %d guest seats + office + WC, " ..
       "%d lights, 360 rotations"):format(own, count, boxes, #approaches, #near))

return visit
