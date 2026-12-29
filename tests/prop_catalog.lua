package.path = "./?.lua;./?/init.lua;" .. package.path

local Catalog = require("games.linden.props.catalog")
local Collision = require("engine.world.collision")
local Grid = require("engine.world.grid")
local Objects = require("engine.world.objects")
local Floors = require("games.linden.placements.polizei.etagen")
local Levels = require("games.linden.levels")
local Furniture = require("games.linden.placements.polizei.moebel")
local objects = require("games.linden.placements")({})
local layout = require("games.linden.layout").withObjects(objects)
local grid = Grid.new(layout.size, layout.extent, layout.generate)
local seats = {
    stuhl = 0.0725, bugholzstuhl = 0, baudi_markt_stuhl = 0.0725, restaurant_stuhl = 0.035,
    polizei_stuhl = 0.0725, polizei_drehstuhl = 0.0725, krankenhaus_wartestuhl = 0.043,
    kneipe_barhocker = 0.052, shop_hocker = 0, krankenhaus_hocker = 0,
    autohaus_sessel = 0.0725, motel_sessel = 0.045, mode_haus_bank = 0.04,
}
local parents = {
    zitrusbaum = "pflanzkuebel", motel_strandrose = "motel_kuebel", kneipe_strandhafer = "kneipe_pflanzfass",
    autohaus_strandhafer = "autohaus_kuebel", polizei_gruenlilie = "polizei_topf", polizei_hortensie = "polizei_topf",
    friseur_tuecher = "friseur_rollwagen", friseur_farbschale = "friseur_rollwagen",
    waescherei_ladung = "waescherei_wagen",
    krankenhaus_monitor = "krankenhaus_rollwagen", krankenhaus_schale = "krankenhaus_rollwagen",
}
local parts = {}
for _, parent in pairs(parents) do parts[parent] = 1 end
parts.friseur_rollwagen = 2

-- Include hand-authored ground floor seats as well as the separate upper-storey indices.
local function checkSeat(item, layer, offset)
    local points = item.shape.seats
    assert(#points == 1 and (points[1].z or 0) == offset)
    local x, z = item.x + item.s * offset, item.z + item.c * offset
    local half, matches = layer.size / 2, 0
    local placed = layer == objects and grid:at(x, z).seats or layer.seats:at(x + half, z + half)
    for _, seat in ipairs(placed or {}) do
        if math.abs(seat.x - x) + math.abs(seat.z - z) < 0.0001 then
            assert(math.cos(item.yaw - seat.yaw) < -0.99999)
            matches = matches + 1
        end
    end
    assert(matches == 1, item.shape.id)
end

-- A hard-coded floor plan must not leave a second obstacle behind when a prop is lifted.
local function checkBody(item, box)
    local shape = item.shape
    assert(#shape.colliders <= 1 and (not shape.colliders[1] or shape.colliders[1].yaw == 0))
    assert(box ~= shape.bounds and box ~= shape.colliders[1] and box.w > 0 and box.h > 0 and box.d > 0)
    assert(math.abs(box.y - box.h / 2) < 0.01 and math.abs(box.x) < box.w / 2 and math.abs(box.z) < box.d / 2)
    if shape.id == "krankenhaus_gruenpflanze" then
        assert(box.w == 0.46 and box.d == 0.46 and math.abs(box.h - 0.578) < 0.001)
    end
    local volume = Objects.volume(item, box)
    for _, solid in ipairs(grid:at(volume.x, volume.z).solids) do
        if not solid.object and not solid.volume then
            assert(not Collision.overlaps(solid, volume.x, volume.z, 0.01), shape.id)
        end
    end
end

local original, reversed = {}, {}
for i, item in ipairs(objects.all) do
    original[item] = {i, item.x, item.y, item.z, item.yaw, item.scale}
    reversed[#objects.all - i + 1] = item
end
local defs = Catalog.list(objects)
local again = Catalog.list(setmetatable({all = reversed}, {__index = objects}))
assert(#defs == #again)
local used, counts, floors = {}, {}, {[0] = 0, 0, 0}
for i, def in ipairs(defs) do
    local item, box, other = def.item, def.box, again[i]
    local shape, id = item.shape, item.shape.id
    assert(i == def.id and i == other.id and other.item == item and original[item] and not used[item])
    assert(shape.levels and def.mass > 0 and def.mass < 60 and box ~= other.box)
    checkBody(item, box)
    local layer = objects
    if Levels.supports(objects, def.floor, item.x, item.z) then
        layer = objects.upperFloor
    elseif def.floor > 0 then
        layer = assert(objects.polizeiFloors[def.floor])
    end
    assert(math.abs(layer.height(item.x, item.z) - item.y) <= 0.04, id)
    if seats[id] then checkSeat(item, layer, seats[id]) else assert(not shape.seats, id) end
    assert(#def.children == (parts[id] or 0) and #other.children == #def.children, id)
    for j, child in ipairs(def.children) do
        assert(original[child] and not used[child] and other.children[j] == child)
        assert(parents[child.shape.id] == id and item.x == child.x and item.z == child.z)
        assert(child.y > item.y and child.y < item.y + 1)
        used[child] = true
    end
    used[item], counts[id], floors[def.floor] = true, (counts[id] or 0) + 1, floors[def.floor] + 1
end

-- No dropped seats, orphaned foliage, reordered placements or altered transforms.
for item, saved in pairs(original) do
    local i, x, y, z, yaw, scale = unpack(saved)
    assert(objects.all[i] == item and item.x == x and item.y == y and item.z == z)
    assert(item.yaw == yaw and item.scale == scale)
    local id = item.shape.id
    if item.fixed then
        assert(not used[item], id)
    elseif seats[id] or parts[id] or id == "krankenhaus_gruenpflanze" then
        assert(used[item], id)
    elseif parents[id] and id ~= "friseur_tuecher" and id ~= "krankenhaus_monitor" then
        assert(used[item], id)
    end
end
for id in pairs(seats) do assert(counts[id], id) end
assert(counts.bugholzstuhl == 10 and counts.stuhl == 3 and counts.pflanzkuebel == 16)
assert(floors[1] == 5 + 10 + 8 and floors[2] == 21)
assert(not counts.friseur_stuhl and not counts.polizei_wc and not counts.baudi_hof_blumenampel)
assert(not counts.kneipe_dartscheibe and not counts.polizei_waffenschrank and not counts.baudi_hof_erde)

-- Distinguish vertically stacked pots from shelf items and unsupported placements away from the station.
local scene = Objects.new(48, function() return 19 end)
local site = scene:group({x = 71, z = -93, yaw = 53})
Floors.add(site)
for floor = 0, 2 do
    local group = floor == 0 and site or Floors.group(site, floor)
    Furniture.plant(group, 1, -3, floor == 1)
end
site:place("polizei_topf", {x = 1, z = -3, lift = 0.85})
site:place("polizei_topf", {x = 21, z = -3, lift = Floors.pitch})
site:place("polizei_hortensie", {x = 1, z = -3, lift = 0.532}).fixed = true
local stacked = Catalog.list(scene)
assert(#stacked == 3)
for _, def in ipairs(stacked) do
    local child = def.children[1]
    assert(#def.children == 1 and math.abs(child.y - def.item.y - 0.532) < 0.0001)
    assert(def.item.y == 19 + def.floor * Floors.pitch)
end
