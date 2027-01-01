-- The server's side of the barriers: who puts them up and where there is room. They stand until the police clears them,
-- also after a restart.
local Barriers = require("games.linden.police.barriers")
local Collision = require("games.linden.vehicles.collision")
local Shift = require("games.linden.jobs.shift")
local Cordon = {}
Cordon.__index = Cordon

function Cordon.new(sim, send, database)
    local self = setmetatable({sim = sim, send = send, database = database, barriers = sim.world.barriers}, Cordon)
    for _, row in ipairs(database and database:read("SELECT id, kind, x, z, yaw FROM barriers ORDER BY id") or {}) do
        local id, kind = tonumber(row[1]), tonumber(row[2])
        if Barriers[kind] then self.barriers:put(id, kind, tonumber(row[3]), tonumber(row[4]), tonumber(row[5])) end
        self.barriers.serial = id
    end
    return self
end

local function tell(self, message)
    for _, player in pairs(self.sim.players) do self.send(player.id, "police " .. message) end
end

local function full(self)
    local count = 0
    for _ in pairs(self.barriers.list) do count = count + 1 end
    return count >= Barriers.most
end

-- Level ground without a wall, a car, a person or another barrier.
local function room(world, kind, x, z, yaw, feet)
    local box = Barriers.box(kind, x, z, yaw, feet)
    if math.abs(world:height(x, z) - feet) > 0.35 or world.terrain and world.terrain.blocked(x, z, 0.3) then return false end
    local spec = {halfWidth = box.w / 2, halfLength = box.d / 2, height = box.h, extent = math.sqrt(box.w^2 + box.d^2) / 2}
    return not Collision.blocked(world.vehicles, {spec = spec}, x, feet + 0.06, z, yaw)
end

function Cordon:place(player, kind)
    local state, world = player.state, self.sim.world
    if not Shift.may(player, "tow") then return "rights" end
    if (state.floor or 0) ~= 0 or state.car or state.lift or state.depth then return "ground" end
    if full(self) then return "barriers" end
    local x = player.x - math.sin(player.yaw) * Barriers.ahead
    local z = player.z - math.cos(player.yaw) * Barriers.ahead
    if not room(world, kind, x, z, player.yaw, world:height(player.x, player.z)) then return "room" end
    self.barriers.serial = self.barriers.serial + 1
    local item = self.barriers:put(self.barriers.serial, kind, x, z, player.yaw)
    if self.database then
        self.database:write("INSERT INTO barriers (id, kind, x, z, yaw) VALUES ($1, $2, $3, $4, $5) ON CONFLICT DO NOTHING",
            item.id, kind, ("%.2f"):format(x), ("%.2f"):format(z), ("%.3f"):format(player.yaw))
    end
    tell(self, "barrier " .. Barriers.write(item))
end

function Cordon:nearest(player)
    local best, distance = nil, Barriers.reach^2
    if (player.state.floor or 0) ~= 0 then return end
    for _, item in pairs(self.barriers.list) do
        local d = (item.x - player.x)^2 + (item.z - player.z)^2
        if d < distance then best, distance = item, d end
    end
    return best
end

local function remove(self, item)
    self.barriers:remove(item.id)
    if self.database then self.database:write("DELETE FROM barriers WHERE id = $1", item.id) end
    tell(self, "unbarrier " .. item.id)
end

function Cordon:pick(player)
    if not Shift.may(player, "tow") then return "rights" end
    local item = self:nearest(player)
    if not item then return "far" end
    remove(self, item)
end

function Cordon:join(player)
    local rows = {}
    for _, item in pairs(self.barriers.list) do rows[#rows + 1] = Barriers.write(item) end
    if #rows > 0 then self.send(player.id, "police barriers\n" .. table.concat(rows, "\n")) end
end

-- A car knocks a cone away.
function Cordon:run()
    if not next(self.barriers.list) then return end
    for _, item in pairs(self.barriers.list) do
        if not Barriers[item.kind].solid then
            for _, car in pairs(self.sim.world.vehicles.list) do
                if math.abs(car.speed) > 0.5 and math.abs(car.y - item.y) < 2
                    and Collision.pedestrian({car}, item.x, item.z, 0.1) then remove(self, item) break end
            end
        end
    end
end

return Cordon
