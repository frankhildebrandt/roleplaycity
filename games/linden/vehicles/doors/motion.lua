local Chassis = require("games.linden.vehicles.chassis")
local Motion = {}
local sin, cos = math.sin, math.cos

-- Turn the frame of the body around its own upright axis. The renderer takes Y-X-Z Euler angles.
local function around(yaw, pitch, roll, a)
    local ca, sa, cp, sp, cr, sr = cos(a), sin(a), cos(pitch), sin(pitch), cos(roll), sin(roll)
    return yaw + math.atan2(sa*cr, sa*sr*sp + ca*cp),
           math.asin(math.max(-1, math.min(1, ca*sp - sa*sr*cp))),
           math.atan2(ca*sr*cp + sa*sp, cr*cp)
end

-- A sliding door first moves out of its opening, then along the side.
local function slide(door, t)
    return door.side * 0.075 * math.min(1, 4*t), door.turn * math.max(0, t - 0.15) / 0.85
end

-- Where the frame of a door lies in the frame of the car, and how far it has turned around Y and X. Shut is 0, open 1.
function Motion.offset(door, t)
    if door.way == "slide" then
        local x, z = slide(door, t)
        return x, 0, z, 0, 0
    elseif door.way == "wing" then
        local a, y, z = -door.turn * t, 0.5, door.front + 0.05
        return door.side * 0.09 * t, y - (y*cos(a) - z*sin(a)), z - (y*sin(a) + z*cos(a)), 0, a
    end
    local x, z, a = door.side * door.x, door.front, door.side * door.turn * t
    if door.way == "leaf" and door.turn > 0 then z = door.rear end
    return x - (x*cos(a) + z*sin(a)), 0, z - (z*cos(a) - x*sin(a)), a, 0
end

-- The place and the angles to draw a door with.
function Motion.place(car, door, t, pitch, roll)
    local x, y, z, turn, tilt = Motion.offset(door, t)
    x, y, z = Chassis.mount(car, pitch, roll, x, y, z)
    if tilt ~= 0 then return x, y, z, Chassis.swing(car.yaw, pitch, roll, tilt) end
    return x, y, z, around(car.yaw, pitch, roll, turn)
end

return Motion
