-- Clip each road to the actual triangles of the horizon. Even a narrow lane stays
-- continuous when the terrain vertices are tens of metres apart.
local Buckets = require("engine.world.buckets")
local Atlas = require("games.linden.island.atlas")
local strip = Buckets.new(192)
local min, max, floor = math.min, math.max, math.floor
local colors = {main = 0x535756, ["local"] = 0x686966, street = 0x696963, trail = 0xb9a376}

local function index(road, a, b)
    local x, z = b.x - a.x, b.z - a.z
    local length = math.sqrt(x*x + z*z)
    if length < 0.001 then return end
    local tx, tz, r = x/length, z/length, road.width/2
    local dx, dz = tx*math.min(r*0.24, length*0.5), tz*math.min(r*0.24, length*0.5)
    local section = {
        {x = a.x - dx - tz*r, z = a.z - dz + tx*r},
        {x = b.x + dx - tz*r, z = b.z + dz + tx*r},
        {x = b.x + dx + tz*r, z = b.z + dz - tx*r},
        {x = a.x - dx + tz*r, z = a.z - dz - tx*r},
        color = colors[road.kind],
        left = min(a.x,b.x) - 1.3*r, top = min(a.z,b.z) - 1.3*r,
        right = max(a.x,b.x) + 1.3*r, bottom = max(a.z,b.z) + 1.3*r,
    }
    strip:add(section, section.left, section.top, section.right, section.bottom)
end

for _, road in ipairs(Atlas.roads) do
    for i = 2, #road.points do index(road, road.points[i-1], road.points[i]) end
end

-- Keep the positive half plane. Vertices on the line belong to both adjoining faces.
local function clip(poly, x, z, offset)
    local last = poly[#poly]
    if not last then return poly end
    local result, from = {}, last.x*x + last.z*z - offset
    for _, v in ipairs(poly) do
        local to = v.x*x + v.z*z - offset
        if from*to < 0 then
            local t = from/(from-to)
            result[#result+1] = {x = last.x + t*(v.x-last.x), z = last.z + t*(v.z-last.z)}
        end
        if to >= 0 then result[#result+1] = v end
        last, from = v, to
    end
    return result
end

local function face(g, poly, height, color)
    if #poly < 3 then return end
    local a, b = poly[1], poly[2]
    local y, h = height(a.x,a.z) + 0.05, height(b.x,b.z) + 0.05
    for i = 3, #poly do
        local c = poly[i]
        local top = height(c.x,c.z) + 0.05
        if (b.z-a.z)*(c.x-a.x) - (b.x-a.x)*(c.z-a.z) > 0.0001 then
            g:triangle(a.x,y,a.z, b.x,h,b.z, c.x,top,c.z, color)
        end
        b, h = c, top
    end
end

local function draw(g, p, height, step, road)
    local x0 = p.x + max(0, floor((road.left-p.x)/step))*step
    local z0 = p.z + max(0, floor((road.top-p.z)/step))*step
    for x = x0, min(p.x+p.size-step, road.right), step do
        local column = clip(clip(road, 1,0,x), -1,0,-x-step)
        if #column >= 3 then
            for z = z0, min(p.z+p.size-step, road.bottom), step do
                local cell = clip(clip(column, 0,1,z), 0,-1,-z-step)
                if #cell >= 3 then
                    face(g, clip(cell, -1,-1,-x-z-step), height, road.color)
                    face(g, clip(cell, 1,1,x+z+step), height, road.color)
                end
            end
        end
    end
end

return function(g, p, height, step)
    local seen = {}
    local size = strip.size
    for x = floor(p.x/size)*size, p.x+p.size, size do
        for z = floor(p.z/size)*size, p.z+p.size, size do
            local list = strip:at(x,z)
            if list then
                for _, road in ipairs(list) do
                    if not seen[road] then
                        seen[road] = true
                        draw(g, p, height, step, road)
                    end
                end
            end
        end
    end
end
