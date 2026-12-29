local Buckets = require("engine.world.buckets")
local floor, min, max = math.floor, math.min, math.max
local Plan = {}
Plan.__index = Plan

function Plan.new()
    return setmetatable({tiles = Buckets.new(48)}, Plan)
end

-- Keep the same outline for vegetation clearance and for the paving cut at patch boundaries.
function Plan:add(kind, x1, z1, x2, z2)
    local strip = {kind = kind, x1 = min(x1,x2), z1 = min(z1,z2), x2 = max(x1,x2), z2 = max(z1,z2)}
    self.tiles:add(strip, strip.x1+24, strip.z1+24, strip.x2+24, strip.z2+24)
end

-- Square ends meet at the centre of each turn, so the outside corner is closed too.
function Plan:lane(width, x, z, u, v, ...)
    local r = width / 2
    assert(x == u or z == v, "An alley must follow the building line")
    self:add("lane", min(x,u)-r, min(z,v)-r, max(x,u)+r, max(z,v)+r)
    if ... then self:lane(width, u, v, ...) end
end

-- A landing reaches the cladding even where the roof overhang makes the solid deeper.
function Plan:step(door)
    local dx, dz, r = door.dx, door.dz, door.width/2
    local x, z = door.x, door.z
    self:add("step", x-dx*door.inset-dz*r, z-dz*door.inset+dx*r, x+dx*1.12+dz*r, z+dz*1.12-dx*r)
end

-- A short perpendicular branch ends inside the common lane, clear of the opposite garden.
function Plan:branch(door, length)
    local dx, dz, x, z = door.dx, door.dz, door.x, door.z
    local r = door.rear and 0.66 or 0.77
    self:add("path", x-dz*r, z+dx*r, x+dx*length+dz*r, z+dz*length-dx*r)
end

function Plan:join(door, limit)
    local dx, dz, x, z = door.dx, door.dz, door.x, door.z
    local best
    for _, t in ipairs({0, limit}) do
        local list = self.tiles:at(x+dx*t+24, z+dz*t+24)
        if list then
            for _, p in ipairs(list) do
                if p.kind == "lane" then
                    local a, b = p.x1-x, p.x2-x
                    local c, d = p.z1-z, p.z2-z
                    local along = (dx*(a+b) + dz*(c+d))/2
                    local span = dx == 0 and math.min(-a,b) or math.min(-c,d)
                    if span >= 0.55 and along >= 0 and along <= limit then
                        best = min(best or along, along)
                    end
                end
            end
        end
    end
    if best and best > 1 then self:branch(door, best) end
    return best
end

local function touches(list, x, z, radius)
    for i = 1, #list do
        local p = list[i]
        local dx, dz = max(p.x1-x, x-p.x2, 0), max(p.z1-z, z-p.z2, 0)
        if dx*dx + dz*dz <= radius*radius then return true end
    end
    return false
end

-- Test a disc in world metres, including the edging and any neighbouring patch it reaches.
function Plan:near(x, z, radius)
    radius = radius or 0
    local size = self.tiles.size
    for i = floor((x+24-radius)/size), floor((x+24+radius)/size) do
        for j = floor((z+24-radius)/size), floor((z+24+radius)/size) do
            local list = self.tiles:at(i*size, j*size)
            if list and touches(list, x, z, radius) then return true end
        end
    end
    return false
end

return Plan
