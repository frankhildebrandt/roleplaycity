-- Two streets may only run side by side where they are about to meet. Elsewhere a house has to fit between them.
local Plan = require("games.linden.klint.plan")
local room, meeting, touch, step = 21, 50, 7, 4

local function samples(points)
    local result = {}
    for i = 2, #points do
        local a, b = points[i-1], points[i]
        local dx, dz = b.x-a.x, b.z-a.z
        local length = math.sqrt(dx*dx+dz*dz)
        local count = math.max(1, math.ceil(length/step))
        for k = i == 2 and 0 or 1, count do
            result[#result+1] = {x = a.x+dx*k/count, z = a.z+dz*k/count, dx = dx/length, dz = dz/length}
        end
    end
    return result
end

local function gap(a, b)
    return math.sqrt((a.x-b.x)^2+(a.z-b.z)^2)
end

local function nearest(point, others)
    local best, found = math.huge, nil
    for _, other in ipairs(others) do
        local distance = gap(point, other)
        if distance < best then best, found = distance, other end
    end
    return best, found
end

local roads = {}
for i, lane in ipairs(Plan.lanes) do roads[i] = {name = lane.name, samples = samples(lane.points)} end

-- Crossings count as meetings, even without a shared point.
local function meetings(a, b)
    local result = {}
    for _, point in ipairs(a.samples) do
        if nearest(point, b.samples) < touch then result[#result+1] = point end
    end
    return result
end

for i, a in ipairs(roads) do
    for j = i+1, #roads do
        local b = roads[j]
        local shared = meetings(a, b)
        for _, point in ipairs(a.samples) do
            local distance, other = nearest(point, b.samples)
            local alongside = math.abs(point.dx*other.dx+point.dz*other.dz) > 0.6
            assert(distance > room or not alongside or nearest(point, shared) < meeting,
                ("%s and %s run %.0f m apart at %.0f / %.0f"):format(a.name, b.name, distance, point.x, point.z))
        end
    end
end
print(("Klint · %d streets, houses fit between all neighbours"):format(#roads))
