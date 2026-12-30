local Chassis = require("games.linden.vehicles.chassis")
local Collision = require("games.linden.vehicles.collision")
local Doors = require("games.linden.vehicles.doors")
local Zones = require("games.linden.vehicles.damage.zones")
local Hinges = {}
local max, min = math.max, math.min

-- Dents of a side, out of 15, that jam the door they hit or take it off.
local jam, off = 4, 9
-- How fast something has to pass an open door to tear it off, in metres per second. Slower, it pushes the door shut.
local tear = 1.5

-- Whether something stands at a place next to the car, and how fast the car passes it.
local function touches(fleet, car, x, z)
    local vx, vz = Collision.motion(car)
    for _, other in pairs(fleet.list) do
        if other ~= car and (other.x - x)^2 + (other.z - z)^2 < (other.spec.extent + 0.1)^2
            and Collision.level(other, car.y + 0.3, 1) then
            local c, s, dx, dz = math.cos(other.yaw), math.sin(other.yaw), x - other.x, z - other.z
            if math.abs(dx*c - dz*s) < other.spec.halfWidth and math.abs(dx*s + dz*c) < other.spec.halfLength then
                local ox, oz = Collision.motion(other)
                return true, math.sqrt((vx - ox)^2 + (vz - oz)^2)
            end
        end
    end
    return fleet.world.blocked and fleet.world:blocked(x, z, 0.03) or false, math.sqrt(vx*vx + vz*vz)
end

-- The outer half of a door that stands open this far. Only doors on hinges reach out far enough to be hit.
local function reach(fleet, car, door, t)
    local length, a = door.rear - door.front, door.turn * t
    for _, part in ipairs({1, 0.6}) do
        local x, z = Chassis.point(car, door.side * (door.x + part * length * math.sin(a)), door.front + part * length * math.cos(a))
        local hit, speed = touches(fleet, car, x, z)
        if hit then return true, speed end
    end
    return false
end

-- How far a door opens before it touches a wall or the next car, from 0 to 1.
function Hinges.room(fleet, car, id)
    local door = Doors.of(car.spec)[id]
    if door.way ~= "hinge" then return 1 end
    for t = 1, 0.3, -0.1 do
        if not reach(fleet, car, door, t) then return t end
    end
    return 0.2
end

-- Open a door after a while and shut it again. Both leaves of a bus door move together.
function Hinges.swing(fleet, car, id, wait, hold)
    local door = Doors.of(car.spec)[id]
    if not door then return end
    car.ajar = car.ajar or {}
    for other = id - 1, id + 1 do
        local leaf = Doors.of(car.spec)[other]
        if other == id or door.way == "leaf" and leaf and math.ceil(other / 2) == math.ceil(id / 2) then
            if Doors.read(car, other) == Doors.open then wait = 0 end
            car.ajar[other] = {wait = wait, hold = hold}
        end
    end
    fleet.ajar[car] = true
end

local function advance(fleet, car, id, timer, dt)
    local state = Doors.read(car, id)
    if state > Doors.open then return false end
    if timer.wait > 0 then
        timer.wait = timer.wait - dt
        return true
    end
    if state == Doors.shut then
        Doors.write(car, id, Doors.open)
        timer.room = Hinges.room(fleet, car, id)
    end
    local door = Doors.of(car.spec)[id]
    if door.way == "hinge" then
        local hit, speed = reach(fleet, car, door, timer.room)
        if hit and speed > tear then
            Doors.write(car, id, Doors.gone)
            return false
        elseif hit then timer.hold = 0 end
    end
    timer.hold = timer.hold - dt
    if timer.hold > 0 then return true end
    Doors.write(car, id, Doors.shut)
    return false
end

-- One tick of all doors that move.
function Hinges.step(fleet, dt)
    for car in pairs(fleet.ajar) do
        for id, timer in pairs(car.ajar) do
            if not advance(fleet, car, id, timer, dt) then car.ajar[id] = nil end
        end
        if not next(car.ajar) or fleet.list[car.id] ~= car then fleet.ajar[car], car.ajar = nil, nil end
    end
end

-- A blow against one side of the car bends the door it meets, z says where in the frame of the car.
function Hinges.strike(car, zone, z)
    if zone ~= Zones.left and zone ~= Zones.right then return end
    local id = Doors.beside(car.spec, zone == Zones.left and -1 or 1, z)
    local door = Doors.of(car.spec)[id]
    if not door or door.way == "leaf" or z < door.front - 0.35 or z > door.rear + 0.35 then return end
    local dents, state = Zones.read(car.dents or 0, zone), Doors.read(car, id)
    if dents >= off or state == Doors.open and dents >= jam then Doors.write(car, id, Doors.gone)
    elseif dents >= jam and state == Doors.shut then Doors.write(car, id, Doors.jammed) end
end

return Hinges
