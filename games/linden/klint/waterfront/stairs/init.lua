local Buckets = require("engine.world.buckets")
-- Local +Z points out to sea from the shoreline. The landing begins behind the crumbling edge of the land and crosses
-- the cap of a quay, the last tread lies deep enough to swim onto. The rails leave room to walk along the cap.
local Stairs = {
    sites = {}, half = 0.95, rail = 0.88, back = -3, handle = 0.4, front = 1.25, tread = 0.28, rise = 0.19, count = 23,
    top = 0.055, bay = 4, bays = 5, guard = 0.95, bed = -6,
}
Stairs.length = Stairs.front + Stairs.count * Stairs.tread
local abs, max, ceil = math.abs, math.max, math.ceil
local near = Buckets.new(16)

for i, p in ipairs(require("games.linden.klint.waterfront.stairs.sites")) do
    local yaw = math.rad(p[3])
    local site = {x = p[1], y = 0, z = p[2], yaw = yaw, cos = math.cos(yaw), sin = math.sin(yaw)}
    Stairs.sites[i] = site
    near:add(site, site.x - 12, site.z - 12, site.x + 12, site.z + 12)
end

function Stairs.point(site, u, v)
    return site.x + u * site.cos + v * site.sin, site.z + v * site.cos - u * site.sin
end

-- The height of the landing or a tread at this distance from the shoreline.
function Stairs.step(v)
    return Stairs.top - max(0, ceil((v - Stairs.front) / Stairs.tread)) * Stairs.rise
end

-- Visit every flight whose footprint comes within this distance of the point.
local function locate(x, z, margin)
    for _, site in ipairs(near:at(x, z) or {}) do
        local dx, dz = x - site.x, z - site.z
        local u, v = dx * site.cos - dz * site.sin, dx * site.sin + dz * site.cos
        if abs(u) <= Stairs.half + margin and v >= Stairs.back - margin and v <= Stairs.length + margin then return v end
    end
end

function Stairs.height(x, z)
    local v = locate(x, z, 0)
    return v and Stairs.step(v)
end

-- Keep boulders and trees away from the flight and from the water in front of it.
function Stairs.clear(x, z, radius)
    return not locate(x, z, radius + 1)
end

-- One solid per side and bay reaches from the bed to the handrail, so nobody slips through below it.
local function solids(site)
    local list = {}
    for side = -1, 1, 2 do
        for i = 0, Stairs.bays do
            local depth = i == 0 and Stairs.front - Stairs.handle or Stairs.bay * Stairs.tread
            local v = i == 0 and Stairs.front - depth / 2 or Stairs.front + (i - 0.5) * depth
            local x, z = Stairs.point(site, side * Stairs.rail, v)
            list[#list + 1] = {
                x = x, y = Stairs.bed, z = z, w = 0.1, d = depth, cos = site.cos, sin = site.sin, volume = true,
                h = Stairs.step(v - depth / 2 + 0.01) + Stairs.guard - Stairs.bed,
            }
        end
    end
    return list
end

function Stairs.populate(cell)
    for _, site in ipairs(Stairs.sites) do
        local dx, dz = site.x - cell.x, site.z - cell.z
        if max(abs(dx), abs(dz)) < 24 + Stairs.length + 1 then
            if dx >= -24 and dx < 24 and dz >= -24 and dz < 24 then
                cell.stairs = cell.stairs or {}
                cell.stairs[#cell.stairs + 1] = site
            end
            site.solids = site.solids or solids(site)
            for _, box in ipairs(site.solids) do
                if max(abs(box.x - cell.x), abs(box.z - cell.z)) <= 24 + 0.7 then cell.solids[#cell.solids + 1] = box end
            end
        end
    end
end

return Stairs
