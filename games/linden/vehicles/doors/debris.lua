local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Doors = require("games.linden.vehicles.doors")
local Debris = {}
local most, life = 10, 60
local gravity, thickness = 9.81, 0.07

-- A door leaves its car with most of the speed, outwards and spinning. Everybody sees a similar flight of their own.
function Debris.throw(fleet, car, id)
    local door = Doors.of(car.spec)[id]
    local cut = door.cuts[1]
    local middle = {x = door.side * door.x, y = (cut[1][2] + cut[2][2]) / 2, z = (door.front + door.rear) / 2}
    local vx, vz = Collision.motion(car)
    local c, s = math.cos(car.yaw), math.sin(car.yaw)
    local x, z = Chassis.point(car, middle.x, middle.z)
    fleet.debris = fleet.debris or {}
    table.insert(fleet.debris, {
        car = car, id = id, middle = middle, side = door.side, time = 0, x = x, y = Chassis.bodyY(car) + middle.y, z = z,
        vx = 0.75 * vx + 2.4 * door.side * c, vy = 2.2, vz = 0.75 * vz - 2.4 * door.side * s,
        yaw = car.yaw, turn = door.side * (2 + 0.2 * math.sqrt(vx*vx + vz*vz)), roll = 0,
    })
    if #fleet.debris > most then table.remove(fleet.debris, 1) end
end

local function fly(world, d, dt)
    d.time = d.time + dt
    if d.rest then return end
    d.vy = d.vy - gravity * dt
    d.x, d.y, d.z, d.yaw = d.x + d.vx * dt, d.y + d.vy * dt, d.z + d.vz * dt, d.yaw + d.turn * dt
    d.roll = math.min(math.pi / 2, d.roll + 3.4 * dt)
    local floor = world:height(d.x, d.z) + thickness + 0.35 * math.cos(d.roll)
    if d.y > floor then return end
    d.y, d.vy = floor, math.max(0, -0.32 * d.vy - 0.4)
    local slow = math.exp(-3.2 * dt)
    d.vx, d.vz, d.turn = d.vx * slow, d.vz * slow, d.turn * slow
    d.rest = d.roll == math.pi / 2 and d.vx^2 + d.vz^2 < 0.02 and d.vy == 0
end

function Debris.step(fleet, dt)
    local list = fleet.debris
    for i = #(list or {}), 1, -1 do
        fly(fleet.world, list[i], dt)
        if list[i].time > life then table.remove(list, i) end
    end
end

-- The door takes over the look it had on the car.
function Debris.keep(fleet, car, parts)
    for _, d in ipairs(fleet.debris or {}) do
        if d.car == car and not d.mesh then d.mesh = parts[d.id] end
    end
end

function Debris.draw(fleet, renderer, eye)
    for _, d in ipairs(fleet.debris or {}) do
        if d.mesh and (d.x - eye.x)^2 + (d.z - eye.z)^2 < 60^2 then
            local roll, m = -d.side * d.roll, d.middle
            local x, y, z = Chassis.turn(0, roll, m.x, m.y, m.z)
            local c, s = math.cos(d.yaw), math.sin(d.yaw)
            renderer:draw(d.mesh, d.x - (x*c + z*s), d.y - y, d.z - (z*c - x*s), d.yaw, 0, roll)
        end
    end
end

return Debris
