local Objects = require("engine.world.objects")
local Pose = require("engine.world.dynamics.pose")
local Dynamics = {}
Dynamics.__index = Dynamics

-- Catalog records belong to this world. Only the original placements and shapes are shared.
function Dynamics.new(world, catalog)
    local self = setmetatable({list = catalog.list(world.objects), ids = {}, hidden = {}, moved = {}}, Dynamics)
    for _, body in ipairs(self.list) do
        local item = body.item
        local box = Objects.volume(item, body.box)
        body.box, box.floor = box, body.floor
        body.w, body.h, body.d = box.w, box.h, box.d
        body.x, body.y, body.z = box.x, box.y + box.h/2, box.z
        body.qx, body.qy, body.qz, body.qw = 0, math.sin(item.yaw/2), 0, math.cos(item.yaw/2)
        body.asleep = true
        body.home = {x = body.x, y = body.y, z = body.z, c = box.cos, s = box.sin, qy = body.qy, qw = body.qw}
        self.ids[item] = body.id
        for _, child in ipairs(body.children) do self.ids[child] = body.id end
    end
    return self
end

-- Keep the catalog body for the root and preserve any separate child colliders.
local function copy(body, item)
    local mesh = {
        object = item, shape = item.shape, scale = item.scale, range = item.range, radius = item.radius,
        boxes = {},
    }
    if item == body.item then
        mesh.boxes[1] = body.box
        if item.shape.seats and item.shape.seats[1] then mesh.seat = {object = item} end
    else
        for i in ipairs(item.shape.colliders) do mesh.boxes[i] = {object = item, volume = true} end
    end
    return mesh
end

local function show(self, body)
    body.meshes = {copy(body, body.item)}
    for i, child in ipairs(body.children) do body.meshes[i+1] = copy(body, child) end
    for _, mesh in ipairs(body.meshes) do
        self.hidden[mesh.object] = true
        self.moved[#self.moved+1] = mesh
    end
end

-- Restore the original grid entries even if their cells have since been evicted.
local function restore(self, body)
    for i = #self.moved, 1, -1 do
        local item = self.moved[i].object
        if self.ids[item] == body.id then
            self.hidden[item] = nil
            table.remove(self.moved, i)
        end
    end
    body.meshes = nil
end

-- Both signs of the same unit quaternion represent the original orientation.
local function atHome(body)
    local home = body.home
    return (body.x-home.x)^2 + (body.y-home.y)^2 + (body.z-home.z)^2 < 1e-12
        and body.qx^2 + body.qz^2 + (body.qy*home.qw - body.qw*home.qy)^2 < 1e-12
end

function Dynamics:set(id, x, y, z, qx, qy, qz, qw, held, asleep)
    local body = self.list[id]
    local length = math.sqrt(qx*qx + qy*qy + qz*qz + qw*qw)
    assert(length > 0 and length < math.huge, "Invalid object rotation")
    body.x, body.y, body.z = x, y, z
    body.qx, body.qy, body.qz, body.qw = qx/length, qy/length, qz/length, qw/length
    body.held, body.asleep = held or nil, not not asleep
    local home = atHome(body)
    if not body.meshes then
        if home then return end
        show(self, body)
    end
    for _, mesh in ipairs(body.meshes) do Pose.update(mesh, body) end
    if home then restore(self, body) end
end

-- Query only displaced boxes. The caller chooses its own height and floor filters.
function Dynamics:visit(x0, z0, x1, z1, callback)
    for _, mesh in ipairs(self.moved) do
        for _, box in ipairs(mesh.boxes) do
            if box.x + box.rx >= x0 and box.x - box.rx <= x1 and box.z + box.rz >= z0 and box.z - box.rz <= z1
                and callback(box) then return true end
        end
    end
    return false
end

return Dynamics
