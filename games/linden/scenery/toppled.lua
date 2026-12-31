local Collision = require("games.linden.vehicles.collision")
local Frame = require("games.linden.scenery.city.frame")
local Walk = require("games.linden.klint.sidewalk")
local cos, max, min, sin, sqrt = math.cos, math.max, math.min, math.sin, math.sqrt
-- Street furniture that a car has knocked over. It leaves the mesh of its tile and tumbles on its own.
local Toppled = {}
Toppled.__index = Toppled
local fall, sight, trust = 0.42, 76, 1
local origin = {x = 0, z = 0}

function Toppled.new()
    return setmetatable({list = {}}, Toppled)
end

local function ground(world, x, z)
    return world:height(x, z) + (z > 10000 and Walk.lift(x, z) or 0)
end

-- The car that has just passed here, with its speed.
local function culprit(world, item)
    local nearest, best = nil, 9^2
    for _, car in pairs(world.vehicles.list) do
        local vx, vz = Collision.motion(car)
        local distance = (car.x - item.x)^2 + (car.z - item.z)^2
        if distance < best and vx*vx + vz*vz > 0.1 then nearest, best = car, distance end
    end
    return nearest
end

-- A slim post falls the way it is pushed. Anything broad and any board falls flat.
local function lean(item, dx, dz)
    local w, d, h = unpack(item.model)
    if max(w, d) < 0.6 * h and not item.model.board then return math.atan2(dx, dz), max(w, d) / 2 end
    local across = d > w and item.yaw + math.pi/2 or item.yaw
    if dx * sin(across) + dz * cos(across) < 0 then across = across + math.pi end
    return across, min(w, d) / 2
end

-- Slide out of the lane, further the faster and the lighter it was hit, but never through a wall.
local function slide(world, item, mass, car)
    if not car then return 0, 0, 0.2, 1 end
    local vx, vz = Collision.motion(car)
    local speed = sqrt(vx*vx + vz*vz)
    local dx, dz = vx / speed, vz / speed
    local aside = max(-1, min(1, (item.x - car.x) * dz - (item.z - car.z) * dx)) * 0.7
    dx, dz = dx + aside * dz, dz - aside * dx
    local reach = min(6, 0.36 * speed * 80 / (80 + mass))
    local y = item.y + 0.4
    local to = {x = item.x + dx * reach, y = y, z = item.z + dz * reach}
    reach = reach * max(0, world:trace({x = item.x, y = y, z = item.z}, to, 0.3) - 0.05)
    return dx * reach, dz * reach, dx, dz
end

-- The mesh points its local +Z where the piece falls, so a single pitch tips it over.
local function topple(world, box, time)
    local item = box.item or box
    item.y = item.y or 0
    local car = culprit(world, item)
    local x, z, dx, dz = slide(world, item, box.brittle, car)
    local yaw, half = lean(item, dx, dz)
    local g = Geometry.new()
    local pose = setmetatable({x = 0, y = 0, z = 0, yaw = item.yaw - yaw}, {__index = item})
    item.model.draw(Frame.new(g, origin, pose, 0), pose)
    g:upload()
    item.fallen = true
    return {box = box, item = item, mesh = g, yaw = yaw, half = half, x = x, z = z, mass = box.brittle,
            y = ground(world, item.x + x, item.z + z), start = car and time or time - 9, loud = car ~= nil}
end

local function raise(self, tiles, id)
    local piece = self.list[id]
    piece.mesh:release()
    piece.item.fallen, self.list[id] = nil, nil
    tiles:renew(piece.cell)
end

-- Expect the server to confirm what the own forecast has knocked over.
local function doubt(world, time)
    for id, guess in pairs(world.fallen or {}) do
        guess.since = guess.since or time
        if world.open[id] or time - guess.since > trust then world.fallen[id] = nil end
    end
end

-- Follow the replicated bits of the loaded cells. Beyond their range a piece stays as it was last seen.
function Toppled:update(world, tiles, player, time)
    world.toppled, self.time = self.list, time
    doubt(world, time)
    local fallen = world.fallen or {}
    for id, piece in pairs(self.list) do
        local box = piece.box
        local near = (box.x - player.x)^2 + (box.z - player.z)^2 < sight^2
        if not tiles.loaded[piece.cell.id] or near and not world.open[id] and not fallen[id] then raise(self, tiles, id) end
    end
    if not next(world.open) and not next(fallen) then return end
    for _, tile in pairs(tiles.loaded) do
        for _, box in ipairs(tile.cell.brittle or {}) do
            local id = box.id
            if not self.list[id] and (world.open[id] or fallen[id]) then
                local piece = topple(world, box, time)
                piece.cell = world.grid:at(piece.item.x, piece.item.z)
                self.list[id] = piece
                tiles:renew(piece.cell)
            end
        end
    end
end

function Toppled:draw(renderer)
    for _, piece in pairs(self.list) do
        local age = max(0, self.time - piece.start)
        local t = min(1, age / fall)
        local pitch = math.pi/2 * t * t
        local far = 1 - math.exp(-5 * age)
        local item = piece.item
        local y = item.y + (piece.y - item.y) * far + piece.half * sin(pitch)
        renderer:draw(piece.mesh, item.x + piece.x * far, y, item.z + piece.z * far, piece.yaw, pitch, 0)
    end
end

-- Let the mixer play each blow once.
function Toppled.noise(world, play)
    for _, piece in pairs(world.toppled or {}) do
        if piece.loud then
            piece.loud = false
            play(piece.item, piece.mass)
        end
    end
end

return Toppled
