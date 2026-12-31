local Game = require("games.linden")
local Objects = require("engine.world.objects")
local World = require("engine.world")
local Seats = require("games.linden.seats")
local layout = Game.layout
local world = World.new(layout.withObjects(require("games.linden.placements")({})))
local guest = Game.spawn(1, "Lea")
local players = {guest}

local function near(a, b)
    return math.abs(a - b) < 0.001
end

local function walk(x, z)
    world:move(guest, x - guest.x, z - guest.z, Game.radius)
    assert(near(x, guest.x) and near(z, guest.z), ("Blocked path to %.2f %.2f"):format(x, z))
end

-- Enter through the working door and walk all the way around the modular counter.
guest.x, guest.z = 0, 1
assert(world:blocked(0, 0, Game.radius) and Game.action(world, guest, players, "use"))
assert(not world:blocked(0, 0, Game.radius) and world:blocked(3, 0, Game.radius))
walk(0, -6.25)
assert(Game.location(world, guest) == "Café Linde")
assert(world:blocked(1.5, -7.65, Game.radius))
walk(-2.16, -6.25)
walk(-2.16, -9)
walk(5.36, -9)
walk(5.36, -6.4)
walk(0, -6.4)
walk(0, 1)
assert(Game.action(world, guest, players, "use"))
assert(world:blocked(0, 0, Game.radius))

-- Each physical chair contributes exactly one seat facing its table.
local tables, chairs, cafe = 0, 0, {}
for _, item in ipairs(world.objects.all) do
    local atCafe = math.abs(item.x) < 6.4 and item.z > -11 and item.z < 4
    if atCafe then cafe[#cafe + 1] = item end
    if atCafe and item.shape.id == "bistrotisch" then
        tables = tables + 1
        for side = -1, 1, 2 do
            local x, z = item.x + side * Seats.chairOffset, item.z
            guest.x, guest.z = x, z + 0.75
            assert(not world:blocked(x, guest.z, Game.radius))
            assert(Game.action(world, guest, players, "use") and guest.state.sitting)
            assert(near(guest.x, x) and near(guest.z, z) and near(guest.yaw, side * math.pi / 2))
            assert(Game.action(world, guest, players, "use") and not guest.state.sitting)
            assert(not world:blocked(guest.x, guest.z, Game.radius))
        end
    elseif atCafe and item.shape.id == "bugholzstuhl" then
        chairs = chairs + 1
        assert(#item.shape.seats == 1)
    end
end
assert(tables == 5 and chairs == 2 * tables)

-- A bouquet stands on the 84 mm well inside each open vase, including the one at the bar.
local bouquets = 0
for _, vase in ipairs(cafe) do
    if vase.shape.id == "blumenvase" then
        local top = near(vase.y, 0.779) and "bistrotisch" or "tresenmodul"
        local support, stems
        for _, item in ipairs(cafe) do
            if item.shape.id == top then
                local box = Objects.volume(item, item.shape.bounds)
                if math.abs(vase.x - box.x) + 0.074 < box.rx and math.abs(vase.z - box.z) + 0.074 < box.rz then
                    support = near(vase.y, box.y + box.h)
                end
            elseif item.shape.id == "tulpen" and near(vase.x, item.x) and near(vase.z, item.z) then
                assert(not stems and near(item.y, vase.y + 0.084))
                assert(#item.shape.colliders == 0 and item.range == vase.range)
                stems = true
            end
        end
        assert(support and stems and #vase.shape.colliders == 0)
        bouquets = bouquets + 1
    end
end
assert(bouquets == tables + 1)

-- A loose detail must have its own clear spot at the height of its support.
local function loose(id, height)
    local found
    for _, item in ipairs(cafe) do
        if item.shape.id == id and near(item.y, height) then
            assert(not found, "Repeated setting " .. id)
            found = item
        end
    end
    assert(found and #found.shape.colliders == 0 and found.range == 32, id)
    local box = Objects.volume(found, found.shape.bounds)
    assert(near(box.y, height), id)
    for _, item in ipairs(cafe) do
        if item ~= found and near(item.y, height) then
            local other = Objects.volume(item, item.shape.bounds)
            assert(math.abs(box.x - other.x) > box.rx + other.rx or math.abs(box.z - other.z) > box.rz + other.rz,
                   id .. " overlaps " .. item.shape.id)
        end
    end
    return box
end

-- Even the coarsest tabletop has a 52 cm inscribed radius.
local function onTable(id, x, z)
    local box = loose(id, 0.779)
    assert((math.abs(box.x - x) + box.rx)^2 + (math.abs(box.z - z) + box.rz)^2 < 0.52^2, id)
    return box
end

onTable("linde_tasse_leer", -3.75, -6.5)
onTable("linde_serviette", -3.75, -6.5)
onTable("linde_kruemel", -3.75, -6.5)
local mat = onTable("linde_untersetzer", 4.35, -3)
local glass = loose("linde_wasserglas", mat.y + mat.h)
assert(math.sqrt((glass.x - mat.x)^2 + (glass.z - mat.z)^2) + glass.w / 2 < 0.062)

-- Measure the saucer against the recessed deck in tray coordinates, clear of the raised rim.
local tray = loose("linde_tablett", 1.08)
assert(math.abs(tray.x - 1.5) + tray.rx < 1.05 and math.abs(tray.z + 7.65) + tray.rz < 0.54)
local served = loose("cappuccino", tray.y + 0.009)
local dx, dz = served.x - tray.x, served.z - tray.z
assert(math.abs(tray.cos * dx - tray.sin * dz) + served.w / 2 < 0.195)
assert(math.abs(tray.sin * dx + tray.cos * dz) + served.d / 2 < 0.125)

-- Reuse a single chair and a cup outside the café, including the rotated seat direction.
local objects = Objects.new(48, function() return 0 end)
require("games.linden.placements.catalog")(objects)
local site = objects:group({x = 7, z = -4, yaw = 90})
site:place("bugholzstuhl", {x = 1})
local cup = site:place("cappuccino", {z = 1, lift = 0.779})
assert(#cup.shape.colliders == 0 and near(cup.x, 8) and near(cup.y, 0.779))
local cell = {x = 0, z = 0, seats = {}, solids = {}}
objects:populate(cell)
local seat = assert(cell.seats[1])
assert(#cell.seats == 1 and near(seat.x, 7) and near(seat.z, -5) and near(seat.yaw, -math.pi / 2))
