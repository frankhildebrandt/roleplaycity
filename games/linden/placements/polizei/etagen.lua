-- Share model instances and 3D boxes. Index seat positions separately on each floor.
local Buckets = require("engine.world.buckets")
local Floors = {pitch = 3.84, centre = -6.04, start = 1.72, finish = 4.52}

function Floors.add(site)
    local objects = site.world
    objects.polizeiSites = objects.polizeiSites or {}
    table.insert(objects.polizeiSites, site)
    objects.polizeiFloors = objects.polizeiFloors or {}
    for number = 1, 2 do
        if not objects.polizeiFloors[number] then
            local lift = Floors.pitch * number
            local layer = {floor = number, seats = Buckets.new(objects.size), breaks = {}}
            function layer.height(x, z) return objects.height(x, z) + lift end
            objects.polizeiFloors[number] = setmetatable(layer, {__index = objects})
        end
    end
end

function Floors.group(site, number)
    local layer = site.world.polizeiFloors[number]
    return layer:group({x = site.x, z = site.z, yaw = math.deg(site.yaw)})
end

-- Local stair coordinates remain independent of placement and rotation.
function Floors.locate(objects, x, z)
    if not objects.polizeiSites then return end
    for _, site in ipairs(objects.polizeiSites) do
        local dx, dz = x - site.x, z - site.z
        local u, depth = dx*site.c - dz*site.s, -dx*site.s - dz*site.c
        if u > -7.76 and u < 7.76 and depth > .12 and depth < 11.08 then
            return u, depth
        end
    end
end

return Floors
