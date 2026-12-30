local Leaf = require("games.linden.doors.leaf")
local designs = require("games.linden.placements.eingangstueren")
local extent = require("games.linden.island.atlas").extent
local first = 9 * (2 * extent + 1)^2
local Doors = {}

-- Leave enough space to pull a door without standing in its arc. Keep nearby seats reachable.
function Doors.reachable(door, player)
    if (player.state and player.state.floor or 0) ~= (door.floor or 0) then return false end
    local x, z = player.x - door.x, player.z - door.z
    local u, v = door.cos*x - door.sin*z, door.sin*x + door.cos*z
    local reach = v * door.swing > 0 and door.depth + 1.1 or 1.76
    return math.abs(u) <= door.w/2 + 0.18 and (door.quay or math.abs(v) <= reach)
end

local function entrance(id, x, y, z, yaw, width, height, style, swing)
    return {
        id = id, x = x, y = y, z = z, yaw = yaw, cos = math.cos(yaw), sin = math.sin(yaw),
        w = width, h = height, d = 0.14, style = style, swing = swing, automatic = true,
        depth = swing == 0 and 0 or width/2,
        reachable = Doors.reachable, leaves = {},
    }
end

-- Keep the same immutable leaf references when the grid evicts a shop.
function Doors.quay(objects, cell, index, x)
    local id = cell.id * 3 + index
    local door = objects.entrances[id]
    if not door then
        door = entrance(id, cell.x + x, 0.018, cell.z, 0, 1.84, 2.94, "quay", -1)
        door.quay = true
        Leaf.add(door, -1)
        Leaf.add(door, 1)
        objects.entrances[id] = door
    end
    cell.doors[#cell.doors + 1] = door
    for _, leaf in ipairs(door.leaves) do cell.solids[#cell.solids + 1] = leaf.box end
    return door
end

-- Reuse the independent GLB and collider already parked beside this particular jamb.
local function parked(objects, door, model, side)
    if not model then return end
    local u = side * door.w/2
    local v = door.swing * (door.single and door.w/2 or door.w/4)
    local x = door.x + u * door.cos + v * door.sin
    local z = door.z - u * door.sin + v * door.cos
    for _, box in ipairs(objects.solids:at(x + objects.size/2, z + objects.size/2) or {}) do
        if box.object and box.object.shape.id == model and (box.x-x)^2 + (box.z-z)^2 < 0.16^2 then return box end
    end
    error("Missing " .. model .. " at " .. x .. ", " .. z)
end

local function place(objects, item, spec, id)
    local u, v = spec.x or 0, spec.z or 0
    local x, z = item.x + item.c*u + item.s*v, item.z - item.s*u + item.c*v
    local yaw = item.yaw + math.rad(spec.yaw or 0)
    local door = entrance(id, x, item.y + 0.026, z, yaw, spec.w, spec.h, spec.style, spec.swing)
    door.single, door.automatic, door.jamb = spec.single, not spec.manual, spec.jamb
    if door.single then door.depth = door.w end
    objects.entrances[id] = door
    x, z = x + objects.size/2, z + objects.size/2
    objects.doors:add(door, x, z, x, z)
    for side = -1, spec.single and -1 or 1, 2 do
        local parkedLeaf = parked(objects, door, spec.model, side)
        local box = Leaf.add(door, side, parkedLeaf)
        if parkedLeaf then
            door.d = box.d
        else
            local reach = door.w + door.d
            objects.solids:add(box, x - reach, z - reach, x + reach, z + reach)
        end
    end
    return door
end

-- Only install entrance controllers in furnished island layouts, never for loose workshop previews.
function Doors.register(objects)
    if objects.entrances then return end
    objects.entrances = {}
    if not objects.venues then return end
    local id = first
    for _, item in ipairs(objects.all) do
        local spec = designs[item.shape.id]
        if spec and not item.index and not item.enclosed then
            id = id + 1
            place(objects, item, spec, id)
            if spec.rear then
                id = id + 1
                place(objects, item, spec.rear, id)
            end
        end
    end
    require("games.linden.klint.breakers.crown").doors(function(origin,spec,number)
        return place(objects,origin,spec,first + 10200 + number)
    end)
    require("games.linden.klint.breakers.flint").doors(function(origin,spec,number)
        return place(objects,origin,spec,16200000 + number)
    end)
    for index, site in ipairs(require("games.linden.klint.stores")) do
        local origin = site.origin
        local item = {x=origin.x, y=0, z=origin.z, yaw=0, c=1, s=0}
        local spec = {w=2.4, h=2.78, style="steel", swing=0, z=0.16}
        place(objects, item, spec, first + 10000 + index)
        if site.id=="klintmorrow" then
            item.y = 0.05
            require("games.linden.klint.houses.washrooms").doors(function(stall,number)
                return place(objects,item,stall,first + 10100 + number)
            end)
        end
    end
end

return Doors
