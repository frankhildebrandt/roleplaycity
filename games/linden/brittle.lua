local Power = require("games.linden.vehicles.power")
-- Small street furniture gives way to a car. A box takes part through its mass in kilograms, box.brittle.
local Brittle = {lifetime = 60, privacy = 40}
local first, half, span = 1e10, 16384, 65536

-- The place is the name, so every client and the server agree about it without exchanging a list.
local function name(box)
    return first + math.floor((box.x + half) * 2) * span + math.floor((box.z + half) * 2)
end

-- Give all brittle boxes of a new cell their replicated bit.
function Brittle.register(cell)
    for _, box in ipairs(cell.solids) do
        if box.brittle then
            box.id = name(box)
            cell.brittle = cell.brittle or {}
            cell.brittle[#cell.brittle + 1] = box
        end
    end
end

-- The forecast of a driver opens the way at once. Only the server tells everybody else.
local function fell(fleet, box)
    local world = fleet.world
    world.fallen = world.fallen or {}
    world.fallen[box.id] = {box = box, age = 0}
    if not fleet.foretold then world.open[box.id] = true end
end

-- Take the box out of the way. The car gives it a share of its momentum.
function Brittle.strike(fleet, car, hit)
    local mass = car.setup and car.setup.mass or Power.mass(car)
    local closing = math.max(0, car.vx * hit.nx + car.vz * hit.nz)
    local loss = closing * hit.box.brittle / (hit.box.brittle + mass)
    car.vx, car.vz = car.vx - loss * hit.nx, car.vz - loss * hit.nz
    fell(fleet, hit.box)
end

-- Nobody should watch a hydrant rise again, or stand in its place.
local function lonely(world, players, box)
    for _, player in pairs(players) do
        if (player.x - box.x)^2 + (player.z - box.z)^2 < Brittle.privacy^2 then return false end
    end
    return not world.vehicles:blocked(box.x, box.z, math.max(box.w, box.d) / 2, box.y)
end

-- Set everything up again after a while.
function Brittle.step(world, players, dt)
    for id, piece in pairs(world.fallen or {}) do
        piece.age = piece.age + dt
        if piece.age > Brittle.lifetime and lonely(world, players, piece.box) then
            world.fallen[id], world.open[id] = nil, nil
        end
    end
end

return Brittle
