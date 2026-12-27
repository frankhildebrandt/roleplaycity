package.path = "./?.lua;./?/init.lua;" .. package.path

local Objects = require("engine.world.objects")
local World = require("engine.world")
local salon = require("games.linden.placements.mode.salon")
local radius = 0.32

local function close(a, b)
    return math.abs(a - b) < 0.00001
end

local function flat()
    return 0
end

local function scene(style)
    local objects = Objects.new(48, flat)
    salon(objects, {x = 0, z = 0}, style)
    return World.new({
        size = objects.size, extent = 4, clearance = 2.08, objects = objects,
        generate = function(cell)
            cell.seats = {}
            objects:populate(cell)
        end,
    })
end

-- Flood only the sales area. A reachable rack must not depend on a detour outside.
local function reachable(world)
    local seen, queue, step = {}, {}, 0.16
    local function key(x, z)
        return x * 256 + z
    end
    local function enter(x, z)
        if math.abs(x*step) > 9.18 or z*step < -10.5 or z*step > -1.6 then return end
        local k = key(x, z)
        if seen[k] ~= nil then return end
        seen[k] = not world:blocked(x*step, z*step, radius)
        if seen[k] then queue[#queue+1] = {x, z} end
    end
    enter(0, -11)
    local index = 1
    while queue[index] do
        local x, z = unpack(queue[index])
        enter(x+1, z)
        enter(x-1, z)
        enter(x, z+1)
        enter(x, z-1)
        index = index + 1
    end
    return function(item, distance)
        local x, z = item.x + distance*item.s, item.z + distance*item.c
        assert(seen[key(math.floor(x/step+.5), math.floor(z/step+.5))], "No approach to " .. item.shape.id)
    end
end

local function visit(world, name)
    for _, x in ipairs({-1.5, 0, 1.5}) do
        local p = {x = x, z = 1}
        world:move(p, 0, -12, radius)
        assert(close(p.z, -11), "Centre aisle blocked")
        assert(world:trace({x = x, z = 0, y = 2.08}, {x = x, z = -11, y = 2.08}) == 1)
    end
    local p = {x = -9.13, z = -10.5}
    world:move(p, 18.26, 0, radius)
    assert(close(p.x, 9.13), "Rear aisle blocked")
    local approach = reachable(world)
    local prefix = "mode_salon_" .. name .. "_"
    local counts, rails = {}, 0
    for _, item in ipairs(world.objects.all) do
        local id = item.shape.id
        local b = Objects.volume(item, item.shape.bounds)
        assert(math.abs(b.x)-b.rx >= 1.5 and math.abs(b.x)+b.rx <= 9.5, id)
        assert(b.z-b.rz >= -10.5 and b.z+b.rz <= -0.5 and b.y >= 0.01199, id)
        if #item.shape.colliders > 0 then assert(world:blocked(item.x, item.z, radius), id) end
        counts[id] = (counts[id] or 0) + 1
        if id:find(prefix .. "staender_") then
            approach(item, 1)
            if counts[id] == 1 then rails = rails + 1 end
        elseif id == prefix .. "kasse" then
            approach(item, 1)
            approach(item, -1)
        elseif id == prefix .. "regal" or id == prefix .. "tisch" then
            approach(item, 1)
        elseif id:find(prefix .. "puppe_") then
            assert(close(math.abs(item.x), 5.5) and close(item.z, -1.05) and close(item.y, .292))
            local from = {x = item.x, y = 1.57, z = 0}
            local to = {x = item.x, y = 1.57, z = -1.05}
            assert(world:trace(from, to) < 1, "Missing mannequin collider")
        end
    end
    assert(counts[prefix .. "puppe_links"] == 1 and counts[prefix .. "puppe_rechts"] == 1)
    local deck = world.objects.library[prefix .. "podest"].colliders[1]
    assert(deck.y + deck.h / 2 <= .28, "Window deck overlaps the figure")
    assert(counts[prefix .. "kasse"] == 1 and counts.autohaus_terminal == 1 and counts.mode_salon_kartenleser == 1)
    assert(counts[prefix .. "regal"] and counts[prefix .. "tisch"] and rails >= 2)
end

-- Vary the terrain under each prop and place a second store across the cell boundary.
local function rotate(style, reference)
    local function slope(x, z)
        return 2.1 + 0.018*x - 0.011*z
    end
    for yaw = 0, 359 do
        local objects = Objects.new(48, slope)
        local origin = {x = 24, z = -24, yaw = yaw, lift = .46, y = yaw % 2 == 0 and 5.2 or nil}
        local group = objects:group(origin)
        salon(objects, origin, style)
        assert(#objects.all == #reference)
        for i, original in ipairs(reference) do
            local item = objects.all[i]
            assert(item.shape.id == original.shape.id and item.scale == original.scale)
            assert(close(item.yaw, group.yaw + original.yaw))
            assert(close(item.x, origin.x + group.c*original.x + group.s*original.z))
            assert(close(item.z, origin.z - group.s*original.x + group.c*original.z))
            assert(close(item.y, original.y + (origin.y or slope(origin.x, origin.z)) + origin.lift))
        end
        if yaw == 37 then
            salon(objects, {x = -48, z = 24, yaw = -90}, style)
            for i = 1, #reference do assert(objects.all[i].shape == objects.all[i+#reference].shape) end
        end
    end
end

for style, name in ipairs({"fundstueck", "wind", "seide", "havn"}) do
    local world = scene(style)
    visit(world, name)
    rotate(style, world.objects.all)
end
print("PASS Mode · vier Verkaufsräume, beide Kassenseiten, Sortimente, Laufwege, 360 Drehwinkel und Höhenversatz")
