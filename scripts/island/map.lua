local atlas = require("games.linden.island.atlas")
local terrain = require("games.linden.island.terrain")
local buildings = require("games.linden.island.buildings")
local map = {}

local function path(points)
    local coordinates = {}
    for i, p in ipairs(points) do coordinates[i] = ("%.1f %.1f"):format(p.x, p.z) end
    return "M" .. table.concat(coordinates, " ")
end

function map.shore()
    local coast = path(atlas.coast) .. "Z"
    for _, lake in ipairs(atlas.lakes) do coast = coast .. path(lake) .. "Z" end
    return coast
end

function map.footprints()
    local output = {}
    for i, b in ipairs(buildings) do
        output[i] = ("M%g %gh%dv%dh-%dZ"):format(b.x - b.w / 2, b.z - b.d / 2, b.w, b.d, b.w)
    end
    for _, item in ipairs(require("games.linden.layout").objects.all) do
        local b = item.shape.bounds
        if math.max(b.w, b.d) * item.scale >= 4 then
            for i, corner in ipairs({{-1,-1}, {1,-1}, {1,1}, {-1,1}}) do
                local u, v = b.x + b.w * corner[1] / 2, b.z + b.d * corner[2] / 2
                output[#output + 1] = ("%s%.1f %.1f"):format(i == 1 and "M" or "L",
                    item.x + u * item.c + v * item.s, item.z - u * item.s + v * item.c)
            end
            output[#output + 1] = "Z"
        end
    end
    return table.concat(output)
end

-- Draw the casing underneath each whole network to keep junctions continuous.
function map.roads(kind, escape)
    local output = {}
    for _, road in ipairs(atlas.roads) do
        if road.kind == kind then
            local label = ("%s · %.0f m"):format(road.name, road.meters)
            if road.speed then label = label .. (" · %d km/h im Plan"):format(road.speed) end
            output[#output + 1] = ('<path d="%s"><title>%s</title></path>'):format(path(road.points), escape(label))
        end
    end
    return table.concat(output)
end

-- The dashed line points at the near edge of a reserved island, outside the displayed area.
function map.ports(escape)
    local output = {}
    for _, port in ipairs(atlas.ports) do
        for _, area in ipairs(atlas.reservations) do
            if area.name == port.target then
                local x = area.x - port.dx * area.w / 2
                local z = area.z - port.dz * area.d / 2
                local ax, az = port.x + port.dx * 940, port.z + port.dz * 680
                local label = escape(area.name)
                output[#output + 1] = ([[
<g><title>%s · reservierter Bereich %d × %d m · keine Überfahrt</title>
<path class="future" d="M%d %dL%d %d"/>
<path class="arrow" transform="translate(%d %d) rotate(%d)" d="M-145 -66L0 0 -145 66 -105 0Z"/>
<text class="port" text-anchor="%s" x="%d" y="%d">%s</text></g>]]):format(
                    label, area.w, area.d, port.x, port.z, x, z, ax, az, port.dx < 0 and 180 or 90,
                    port.dx < 0 and "middle" or "start", ax + 185, az - 145, label)
            end
        end
    end
    return table.concat(output)
end

-- Sample the route by travelled distance, including each named junction once.
function map.profile()
    local points, distance, peak = {}, 0, 0
    for _, road in ipairs(atlas.roads) do
        if road.speed then
            for i = 2, #road.points do
                local a, b = road.points[i - 1], road.points[i]
                local length = math.sqrt((b.x - a.x)^2 + (b.z - a.z)^2)
                local n = math.ceil(length / 36)
                for j = #points == 0 and 0 or 1, n do
                    local t = j / n
                    local h = terrain.sample(a.x + t * (b.x - a.x), a.z + t * (b.z - a.z)) - terrain.sea
                    points[#points + 1] = {x = distance + length * t, z = h}
                    peak = math.max(peak, h)
                end
                distance = distance + length
            end
        end
    end
    for _, p in ipairs(points) do
        p.x, p.z = p.x * 300 / distance, 54 - p.z * 49 / math.max(1, peak)
    end
    return path(points), ("%.0f"):format(peak)
end

return map
