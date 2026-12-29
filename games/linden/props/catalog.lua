local Floors = require("games.linden.placements.polizei.etagen")
local Levels = require("games.linden.levels")
local models = require("games.linden.props.catalog.models")
local Catalog = {}
local abs = math.abs

-- Only accept floor-supported props. Paving, rugs and interior slabs add a few centimetres.
local function storey(objects, item)
    local lift = item.y - objects.height(item.x, item.z)
    local floor = math.floor(lift / Floors.pitch + 0.5)
    if abs(lift - floor * Floors.pitch) > 0.04 then return end
    if floor == 0 then return 0 end
    if floor == 1 and Levels.supports(objects, floor, item.x, item.z) then return floor end
    if objects.polizeiFloors and objects.polizeiFloors[floor] and Floors.locate(objects, item.x, item.z) then
        return floor
    end
end

-- Use the solid pot or frame, leaving foliage outside. Small props may have no player collider.
local function body(shape, model)
    local box = shape.colliders[1] or shape.bounds
    return {
        x = box.x, y = box.y, z = box.z,
        w = model.diameter or box.w, h = box.h, d = model.diameter or box.d,
    }
end

-- Placement order can vary between Lua states. Never sort the shared world array.
local function before(a, b)
    if a.shape.id ~= b.shape.id then return a.shape.id < b.shape.id end
    if a.x ~= b.x then return a.x < b.x end
    if a.z ~= b.z then return a.z < b.z end
    if a.y ~= b.y then return a.y < b.y end
    if a.yaw ~= b.yaw then return a.yaw < b.yaw end
    return a.scale < b.scale
end

-- Match independently rotated parts at the same anchor, including the two citrus planting depths.
local function children(item, parts, groups)
    local result = {}
    if not parts then return result end
    for id, lift in pairs(parts) do
        for _, child in ipairs(groups[id]) do
            if child.x == item.x and child.z == item.z and abs(child.y - item.y - lift * item.scale) < 0.02 then
                result[#result + 1] = child
            end
        end
    end
    table.sort(result, before)
    return result
end

-- Index only potential children, independent of whether they appear before or after their roots.
local function collect(items)
    local roots, groups = {}, {}
    for _, model in pairs(models) do
        for id in pairs(model.parts or {}) do groups[id] = {} end
    end
    for _, item in ipairs(items) do
        local shape = item.shape
        if not item.fixed and shape.levels then
            local model, group = models[shape.id], groups[shape.id]
            if model and (not model.seat or (shape.seats and #shape.seats == 1)) then
                roots[#roots + 1] = item
            elseif group then
                group[#group + 1] = item
            end
        end
    end
    table.sort(roots, before)
    return roots, groups
end

-- Keep the mesh references shared and the physics records private to the calling world.
function Catalog.list(objects)
    local roots, groups = collect(objects.all)
    local defs = {}
    for _, item in ipairs(roots) do
        local floor = storey(objects, item)
        if floor then
            local model = models[item.shape.id]
            defs[#defs + 1] = {
                id = #defs + 1, item = item, floor = floor, mass = model.mass * item.scale^3,
                box = body(item.shape, model), children = children(item, model.parts, groups),
            }
        end
    end
    return defs
end

return Catalog
