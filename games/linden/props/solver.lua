local Levels = require("games.linden.levels")
local Solver = {}
Solver.__index = Solver
local sin, cos, abs = math.sin, math.cos, math.abs

function Solver.new(world)
    return setmetatable({world = world, active = {}}, Solver)
end

-- Terrain and buildings only enter the solver within reach of a waking object.
function Solver:surface(body)
    local x, z = body.x, body.z
    local level = Levels.view(self.world, body.floor)
    local y = level:height(x, z)
    local id = self.nextID
    local function add(w, h, d, cx, cy, cz, angle)
        id = id - 1
        self.scene:box(id, 0, w, h, d, cx, cy, cz, 0, sin(angle/2), 0, cos(angle/2), 0.74, 0.04)
    end
    local cellX, cellZ = math.floor(x / 2), math.floor(z / 2)
    for i = cellX-1, cellX+1 do
        for j = cellZ-1, cellZ+1 do
            local tile = body.floor*1e9 + i*20000 + j
            if not self.solids[tile] then
                self.solids[tile] = true
                local cx, cz = i*2+1, j*2+1
                add(2, 0.36, 2, cx, level:height(cx, cz) - 0.18, cz, 0)
            end
        end
    end
    level:solids(x-2, z-2, x+2, z+2, function(box)
        local bottom, height = box.y or y, box.h or 2
        local other = self.world.dynamic.ids[box.object]
        if other then
            local neighbor = self.world.dynamic.list[other]
            if not self.active[other] and not neighbor.held and not self.neighbors[other]
                and abs(neighbor.x - x) < 2.8 and abs(neighbor.z - z) < 2.8 then
                self.neighbors[other] = true
                self:insert(neighbor, 0)
            end
        elseif not self.solids[box] and bottom + height > y + 0.04 and bottom < y + 2.25
            and abs(box.x-x) < 2 + (box.rx or box.w/2) and abs(box.z-z) < 2 + (box.rz or box.d/2) then
            self.solids[box] = true
            add(box.w, height, box.d, box.x, bottom + height/2, box.z, math.atan2(box.sin or 0, box.cos or 1))
        end
    end)
    self.nextID = id
    self.active[body.id] = {x = x, z = z}
end

function Solver:insert(b, mass)
    self.scene:box(b.id, mass, b.w, b.h, b.d, b.x, b.y, b.z, b.qx, b.qy, b.qz, b.qw, 0.75, 0.04)
end

function Solver:detach(id)
    if self.scene then
        self.scene:remove(id)
        self.active[id], self.neighbors[id] = nil, nil
    end
end

function Solver:wake(body)
    if self.active[body.id] then return end
    if not self.scene then
        self.scene = Physics.new(-9.81)
        self.nextID, self.solids, self.neighbors = 0, {}, {}
    end
    self:detach(body.id)
    self:insert(body, body.mass)
    self.active[body.id] = true
    self:surface(body)
end

-- A high contact creates torque. A slow brush transfers little momentum to a heavy planter.
function Solver:push(body, player, dx, dz)
    local speed = player.pushSpeed or 1.55
    local force = math.min(29, body.mass * 0.92) * speed * 0.38
    local high = math.min(0.42, body.h * 0.42) * math.min(1, (speed/5.8)^2)
    self:wake(body)
    self.scene:impulse(body.id, dx*force, 0, dz*force,
        body.x - dx*body.w/2, body.y + high, body.z - dz*body.d/2)
end

function Solver:step(dt)
    if not self.scene then return end
    self.scene:step(dt)
    local dynamic = self.world.dynamic
    for id, area in pairs(self.active) do
        local x, y, z, qx, qy, qz, qw, asleep = self.scene:state(id)
        dynamic:set(id, x, y, z, qx, qy, qz, qw, nil, asleep)
        if asleep then
            self.active[id], self.neighbors[id] = nil, true
            self.scene:remove(id)
            self:insert(dynamic.list[id], 0)
        elseif (area.x-x)^2 + (area.z-z)^2 > 0.9^2 then
            self:surface(dynamic.list[id])
        end
    end
    if not next(self.active) then self.scene, self.solids, self.neighbors = nil, nil, nil end
end

return Solver
