-- Cones, barriers and road blocks. Both ends of the connection know all of them and run into the same boxes.
local Barriers = {most = 60, ahead = 1.3, reach = 2.2,
    {name = "Pylon", w = 0.38, d = 0.38, h = 0.72},
    {name = "Absperrgitter", w = 2.2, d = 0.5, h = 1.1, solid = true},
    {name = "Sperrschranke", w = 2.6, d = 0.44, h = 1.05, solid = true},
}
Barriers.__index = Barriers

function Barriers.new(world)
    return setmetatable({world = world, list = {}, boxes = {}, serial = 0}, Barriers)
end

function Barriers.box(kind, x, z, yaw, y)
    local form, c, s = Barriers[kind], math.cos(yaw), math.sin(yaw)
    return {object = {}, volume = true, x = x, y = y, z = z, w = form.w, d = form.d, h = form.h, cos = c, sin = s,
            rx = (math.abs(c) * form.w + math.abs(s) * form.d) / 2, rz = (math.abs(s) * form.w + math.abs(c) * form.d) / 2}
end

function Barriers:put(id, kind, x, z, yaw)
    local y = self.world:height(x, z)
    local item = {id = id, kind = kind, x = x, y = y, z = z, yaw = yaw}
    self.list[id] = item
    if Barriers[kind].solid then self.boxes[id] = Barriers.box(kind, x, z, yaw, y) end
    return item
end

function Barriers:remove(id)
    self.list[id], self.boxes[id] = nil, nil
end

function Barriers:clear()
    self.list, self.boxes = {}, {}
end

function Barriers:visit(x0, z0, x1, z1, callback)
    for _, box in pairs(self.boxes) do
        if box.x + box.rx >= x0 and box.x - box.rx <= x1 and box.z + box.rz >= z0 and box.z - box.rz <= z1
            and callback(box) then return true end
    end
    return false
end

local row = "%d %d %.2f %.2f %.2f"

function Barriers.write(item)
    return row:format(item.id, item.kind, item.x, item.z, item.yaw)
end

function Barriers:read(text)
    local id, kind, x, z, yaw = text:match("^(%d+) ([1-3]) (%-?[%d.]+) (%-?[%d.]+) (%-?[%d.]+)$")
    if id then return self:put(tonumber(id), tonumber(kind), tonumber(x), tonumber(z), tonumber(yaw)) end
end

return Barriers
