-- All stretchers that are out of their ambulance or carry somebody. An empty one in its rail needs no record. The server
-- and every client keep the same list.
local Beds = require("games.linden.rest.beds")
local Chassis = require("games.linden.vehicles.chassis")
local Medics = require("games.linden.aid.medics")
local Mesh = require("games.linden.aid.litter.mesh")
local Numbers = require("games.linden.aid.litter.numbers")
local Track = require("games.linden.aid.litter.track")
local Litters = {}
Litters.__index = Litters
local abs, sin, cos, pi, max = math.abs, math.sin, math.cos, math.pi, math.max

-- The pillow and the cover in the terms of every other bed.
local surface = {top = 0.795, head = 0.80, lumbar = 0.01, back = 0.07, neck = 0.11}

function Litters.new(world)
    return setmetatable({world = world, list = {}}, Litters)
end

function Litters:add(id, car)
    local bed = setmetatable({
        id = Numbers.beds + id, item = {}, head = surface.head, runner = 0, board = 0, pillow = 0, surface = surface,
        halfWidth = Mesh.width / 2, halfLength = Track.half,
    }, Beds)
    local litter = {id = id, car = car, stage = "car", bed = bed, x = 0, y = 0, z = 0, yaw = 0, floor = 0, time = 0}
    bed.litter = litter
    litter.box = {volume = true, w = Mesh.width, d = Mesh.length, h = Mesh.top, object = litter, litter = litter}
    self.list[id] = litter
    return litter
end

-- Move the bed and the collider along with the stretcher.
function Litters:settle(litter, pusher, time)
    litter.known = Track.place(self.world, litter, pusher, time)
    if not litter.known then return false end
    local bed, box = litter.bed, litter.box
    local c, s = cos(litter.yaw), sin(litter.yaw)
    bed.x, bed.z, bed.y, bed.item.y = litter.x, litter.z, litter.y + surface.top, litter.y
    bed.c, bed.s, bed.yaw, bed.pitch = c, s, litter.yaw % (2*pi) - pi, litter.pitch
    box.x, box.y, box.z, box.cos, box.sin = litter.x, litter.y, litter.z, c, s
    box.rx, box.rz = (abs(c)*box.w + abs(s)*box.d)/2, (abs(s)*box.w + abs(c)*box.d)/2
    return true
end

-- Nobody walks through a stretcher on the road. In the car the car itself is in the way.
function Litters:visit(x0, z0, x1, z1, visit)
    for _, litter in pairs(self.list) do
        local box = litter.box
        if litter.known and (litter.stage == "free" or litter.stage == "push")
            and box.x + box.rx >= x0 and box.x - box.rx <= x1 and box.z + box.rz >= z0 and box.z - box.rz <= z1
            and visit(box) then return true end
    end
    return false
end

-- The one in front of somebody never stops them, and everybody can step back from one.
function Litters.passes(player, litter, x, z)
    if Numbers.pushing(player.state) == litter.id then return true end
    return (litter.x - player.x)*(x - player.x) + (litter.z - player.z)*(z - player.z) <= 0
end

function Litters:of(car)
    for _, litter in pairs(self.list) do if litter.car == car.id then return litter end end
end

-- The car whose stretcher somebody lies on, as long as it is inside.
function Litters:inside(player)
    local litter = self.list[Numbers.lying(player.state)]
    return litter and litter.stage == "car" and self.world.vehicles.list[litter.car] or nil
end

-- Somebody on a seat beside the stretcher, and whoever lies on it.
function Litters:attends(player, patient)
    local car = self:inside(patient)
    return car ~= nil and player.state.car == car.id and (player.state.seat or 1) > 2
end

local function free(player)
    local s = player.state
    return player.created ~= false and not player.flight and not (s.car or s.bed or s.sitting or s.ragdoll or s.climb
        or s.depth or s.device or s.lift or s.activity or s.tend or s.cuffs)
end

-- Metres from somebody to the edge of a stretcher.
local function gap(litter, player)
    local u, v = litter.bed:localPoint(player)
    return math.sqrt(max(0, abs(u) - Mesh.width/2)^2 + max(0, abs(v) - Track.half)^2)
end

-- The ambulance whose rear doors are in reach. A stretcher in front of somebody makes the way longer.
function Litters:gate(player, pushing)
    if (player.state.floor or 0) ~= 0 then return end
    for _, car in pairs(self.world.vehicles.list) do
        local spec = car.spec
        if spec.litter and abs(car.x - player.x) < 8 and abs(car.z - player.z) < 8 and abs(car.speed) < 0.1
            and not car.tumbling and abs(car.y - self.world:height(player.x, player.z)) < 0.6 then
            local dx, dz = player.x - car.x, player.z - car.z
            local c, s = cos(car.yaw), sin(car.yaw)
            local u, v = c*dx - s*dz, s*dx + c*dz - spec.halfLength
            if abs(u) < (pushing and 1.9 or 1.35) and v > 0 and v < (pushing and 4.2 or 1.7) then return car end
        end
    end
end

-- What the key for the surroundings does at a stretcher, and the one it means. Only the clinic on duty moves them.
function Litters:offer(player)
    local state = player.state
    local mine = self.list[Numbers.pushing(state)]
    if mine then
        if mine.stage ~= "push" then return "wait", mine end
        local car = self:gate(player, true)
        if car and car.id == mine.car then return "load", mine end
        return "park", mine
    end
    if state.carry or not free(player) or not Medics.is(player) then return end
    local nearest, best
    for _, litter in pairs(self.list) do
        if litter.stage == "free" and litter.known and litter.floor == (state.floor or 0) then
            local distance = gap(litter, player)
            if distance < (best or 1.1) then nearest, best = litter, distance end
        end
    end
    if nearest then return "push", nearest end
    local car = self:gate(player)
    if not car then return end
    local litter = self:of(car)
    if not litter or litter.stage == "car" then return "unload", car end
end

-- The closest empty stretcher beside somebody on the ground.
function Litters:beside(player)
    local found, best
    for _, litter in pairs(self.list) do
        if litter.stage == "free" and litter.known and litter.floor == (player.state.floor or 0)
            and not self:occupied(litter) then
            local distance = gap(litter, player)
            if distance < (best or 2.6) then found, best = litter, distance end
        end
    end
    return found
end

function Litters:occupied(litter)
    return litter.taken == true or litter.patient ~= nil
end

-- Beds to lie down on without any help.
function Litters:beds()
    local beds = {}
    for _, litter in pairs(self.list) do
        if litter.stage == "free" and litter.known then beds[#beds+1] = litter.bed end
    end
    return beds
end

function Litters:bed(number)
    local litter = self.list[number - Numbers.beds]
    return litter and litter.known and litter.bed or nil
end

return Litters
