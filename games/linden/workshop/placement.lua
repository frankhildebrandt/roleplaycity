local Objects = require("engine.world.objects")
local Collision = require("engine.world.collision")
local Lanes = require("games.linden.island.lanes")
local Atlas = require("games.linden.island.atlas")
local Placement = {}
local abs = math.abs

-- Test both pairs of horizontal separating axes and the vertical interval.
local function separate(a, b)
    local c, s = a.cos or 1, a.sin or 0
    local u, v = b.cos or 1, b.sin or 0
    local cos, sin = abs(c * u + s * v), abs(c * v - s * u)
    local dx, dz = b.x - a.x, b.z - a.z
    return 2 * abs(dx * c - dz * s) >= a.w + b.w * cos + b.d * sin - 0.001
        or 2 * abs(dx * s + dz * c) >= a.d + b.w * sin + b.d * cos - 0.001
end

local function overlap(a, b)
    local y = b.y or 0
    return a.y < y + b.h and a.y + a.h > y and not separate(a, b) and not separate(b, a)
end

local function occupied(world, box, skip)
    return world.grid:visit(box.x - box.rx, box.z - box.rz, box.x + box.rx, box.z + box.rz, function(cell)
        for _, solid in ipairs(cell.solids) do
            if not solid.vegetation and (not skip or solid.object ~= skip) and overlap(box, solid) then
                return true
            end
        end
    end)
end

local function public(x, z)
    if Lanes.nearest(x, z) < 0.35 then return true end
    if abs(x) < 6 and z >= 2 and z < 9 then return true end
    for _, point in pairs(Atlas.targets) do
        if abs(point.x - x) < 2.2 and abs(point.z - z) < 2.2 then return true end
    end
    return false
end

-- Trees may overhang a path. Test the trunk or walls rather than the visual bounding box.
function Placement.check(world, item, skip)
    if item.shape.broken then return "Modell neu exportieren" end
    if world.terrain.blocked(item.x, item.z) then return "Außerhalb der Insel" end
    for _, localBox in ipairs(item.shape.colliders) do
        local b = Objects.volume(item, localBox)
        if occupied(world, b, skip) then return "Überlappt ein Hindernis" end
        if b.y < item.y + world.clearance then
            local nx, nz = math.ceil(b.w / 2), math.ceil(b.d / 2)
            for i = 0, nx do
                for j = 0, nz do
                    local u, v = (i / nx - 0.5) * b.w, (j / nz - 0.5) * b.d
                    local x, z = b.x + u * b.cos + v * b.sin, b.z - u * b.sin + v * b.cos
                    if public(x, z) then return "Straße oder Ankunftspunkt freihalten" end
                    if world.terrain.blocked(x, z) then return "Kante liegt im Wasser" end
                end
            end
        end
    end
end

function Placement.pick(objects, eye, ray)
    local depth, hit = 1
    local endpoint = {x = eye.x + ray.x * 450, y = eye.y + ray.y * 450, z = eye.z + ray.z * 450}
    for _, item in ipairs(objects.editable) do
        local box = Objects.volume(item, item.shape.bounds)
        local d = Collision.trace(box, eye, endpoint, 0.025)
        if d < depth then hit, depth = item, d end
    end
    return hit
end

return Placement
