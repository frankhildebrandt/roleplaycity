local Buckets = require("engine.world.buckets")
local Prototype = require("engine.world.prototype")
local Objects = {}
Objects.__index = Objects
local Group = {}
Group.__index = Group
local abs = math.abs

local function transform(origin, x, z)
    return origin.x + origin.c * x + origin.s * z, origin.z - origin.s * x + origin.c * z
end

function Objects.new(size, height)
    return setmetatable({
        size = size, height = height, library = {}, all = {}, visibility = Buckets.new(192),
        solids = Buckets.new(size), seats = Buckets.new(size), doors = Buckets.new(size), footprints = Buckets.new(size),
        plants = Buckets.new(size),
    }, Objects)
end

function Objects:define(id, config)
    assert(not self.library[id], "Duplicate object definition " .. id)
    self.library[id] = Prototype.load(id, config)
    return self.library[id]
end

-- The same object-local frame drives rendering, collision and interactive seat positions.
function Objects.volume(instance, box)
    local scale = instance.scale
    local x, z = transform(instance, box.x, box.z)
    local yaw = instance.yaw + (box.yaw or 0)
    local w, d, h = box.w * scale, box.d * scale, box.h * scale
    local c, s = math.cos(yaw), math.sin(yaw)
    return {
        x = x, y = instance.y + box.y * scale - h / 2, z = z, w = w, d = d, h = h,
        cos = c, sin = s, volume = true, object = instance,
        rx = (abs(c) * w + abs(s) * d) / 2, rz = (abs(s) * w + abs(c) * d) / 2,
    }
end

local function measure(item)
    local shape = item.shape
    local bounds = Objects.volume(item, shape.bounds)
    local radius = math.max(bounds.rx, bounds.rz, bounds.h * 0.5)
    item.radius = radius * 1.74
    item.cx, item.cz = bounds.x, bounds.z
    local detail = radius < 0.5 and #shape.colliders == 0
    item.range = shape.range or (detail and 32) or math.max(90, math.min(1100, 55 * radius))
    return bounds
end

function Objects:index(item, bounds)
    local shape, half = item.shape, self.size / 2
    local r = item.range + item.radius
    if shape.grow then
        self.plants:add(shape.grow(item), item.x + half, item.z + half, item.x + half, item.z + half)
    else
        self.visibility:add(item, bounds.x - r, bounds.z - r, bounds.x + r, bounds.z + r)
    end
    self.footprints:add(bounds, bounds.x - bounds.rx - 6, bounds.z - bounds.rz - 6,
                       bounds.x + bounds.rx + 6, bounds.z + bounds.rz + 6)
    for _, box in ipairs(shape.colliders) do
        local b = Objects.volume(item, box)
        local x, z = b.x + half, b.z + half
        self.solids:add(b, x - b.rx, z - b.rz, x + b.rx, z + b.rz)
    end
    for _, seat in ipairs(shape.seats or {}) do
        local x, z = transform(item, seat.x or 0, seat.z or 0)
        local yaw = (item.yaw + math.rad(seat.yaw or 180) + math.pi) % (2 * math.pi) - math.pi
        self.seats:add({x = x, z = z, yaw = yaw, object = item}, x + half, z + half, x + half, z + half)
    end
end

function Objects:group(origin)
    local yaw = math.rad(origin.yaw or 0)
    return setmetatable({
        world = self, x = origin.x, z = origin.z, yaw = yaw, c = math.cos(yaw), s = math.sin(yaw),
    }, Group)
end

-- A piece stands on the ground plus its lift, or at the altitude somebody has already worked out.
function Group:preview(id, offset)
    local world = self.world
    local x, z = transform(self, offset.x or 0, offset.z or 0)
    local yaw = self.yaw + math.rad(offset.yaw or 0)
    local scale = offset.scale or 1
    assert(scale > 0 and scale <= 100, "Invalid object scale")
    local item = {
        x = x, y = offset.altitude or world.height(x, z) + (offset.lift or 0), z = z, yaw = yaw, scale = scale,
        c = math.cos(yaw) * scale, s = math.sin(yaw) * scale,
        shape = world.library[id] or world:define(id, {}),
    }
    return item, measure(item)
end

function Group:place(id, offset)
    local item, bounds = self:preview(id, offset)
    self.world.all[#self.world.all + 1] = item
    self.world:index(item, bounds)
    return item
end

function Group:row(id, row)
    for i = 0, row.count - 1 do
        self:place(id, {x = (row.x or 0) + (row.dx or 0) * i, z = (row.z or 0) + (row.dz or 0) * i,
                        yaw = row.yaw, scale = row.scale, lift = row.lift})
    end
end

function Objects:place(id, point)
    return self:group({x = 0, z = 0}):place(id, point)
end

-- Register a single-collider leaf in exactly one cell, even when it straddles a boundary.
function Objects:door(leaf, id, reachable)
    assert(#leaf.shape.colliders == 1, "Door needs one collider")
    local collider = leaf.shape.colliders[1]
    local x, z = transform(leaf, collider.x, collider.z)
    x, z = x + self.size / 2, z + self.size / 2
    for _, box in ipairs(self.solids:at(x, z) or {}) do
        if box.object == leaf then
            leaf.door = true
            box.id, box.reachable = id, reachable
            self.doors:add(box, x, z, x, z)
            return box
        end
    end
    error("Missing door collider")
end

function Objects:clear(x, z, gap)
    local boxes = self.footprints:at(x, z)
    if boxes then
        for _, b in ipairs(boxes) do
            if abs(b.x - x) < b.rx + gap and abs(b.z - z) < b.rz + gap then return false end
        end
    end
    return true
end

-- Placed trees belong to the scenery of a cell, so its mesh shows them.
function Objects:planted(cell)
    return self.plants:at(cell.x, cell.z) or {}
end

function Objects:populate(cell)
    cell.planted = self:planted(cell)
    for _, box in ipairs(self.solids:at(cell.x, cell.z) or {}) do cell.solids[#cell.solids + 1] = box end
    for _, door in ipairs(self.doors:at(cell.x, cell.z) or {}) do cell.doors[#cell.doors + 1] = door end
    for _, seat in ipairs(self.seats:at(cell.x, cell.z) or {}) do cell.seats[#cell.seats + 1] = seat end
end

return Objects
