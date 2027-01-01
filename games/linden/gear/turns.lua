-- Turns {w, x, y, z} that place a model which the renderer draws on its own.
local Rotation = require("games.linden.character.animation.rotation")
local Turns = {}
local sqrt = math.sqrt

-- Lean a hanging thing so that its floor points along (x, -1, z).
function Turns.hang(q, x, z)
    local length = sqrt(x*x + 1 + z*z)
    local dx, dy, dz = x / length, -1 / length, z / length
    local w = 1 - dy
    local size = 1 / sqrt(w*w + dz*dz + dx*dx)
    q[1], q[2], q[3], q[4] = w * size, -dz * size, 0, dx * size
    return q
end

-- Lay a standing thing onto ground with this upward normal.
function Turns.ground(q, x, y, z)
    local w = 1 + y
    local size = 1 / sqrt(w*w + z*z + x*x)
    q[1], q[2], q[3], q[4] = w * size, z * size, 0, -x * size
    return q
end

-- Turn a model so that its top points along u and its front along v. Both are unit vectors at right angles.
function Turns.axes(q, u, v)
    local rx, ry, rz = u[2]*v[3] - u[3]*v[2], u[3]*v[1] - u[1]*v[3], u[1]*v[2] - u[2]*v[1]
    local w = 1 + rx + u[2] + v[3]
    if w > 1e-3 then
        q[1], q[2], q[3], q[4] = w, u[3] - v[2], v[1] - rz, ry - u[1]
    elseif rx >= u[2] and rx >= v[3] then
        q[1], q[2], q[3], q[4] = u[3] - v[2], 1 + rx - u[2] - v[3], ry + u[1], v[1] + rz
    elseif u[2] >= v[3] then
        q[1], q[2], q[3], q[4] = v[1] - rz, ry + u[1], 1 - rx + u[2] - v[3], u[3] + v[2]
    else
        q[1], q[2], q[3], q[4] = ry - u[1], v[1] + rz, u[3] + v[2], 1 - rx - u[2] + v[3]
    end
    local size = 1 / sqrt(q[1]^2 + q[2]^2 + q[3]^2 + q[4]^2)
    for i = 1, 4 do q[i] = q[i] * size end
    return q
end

function Turns.yaw(q, angle)
    return Rotation.around(q, 0, 1, 0, angle)
end

-- Return eight numbers for one model: its floor in the world, its size and its turn. "pin" is the point of the model
-- that comes to rest at x, y, z.
function Turns.place(row, x, y, z, scale, q, pin)
    local px, py, pz = Rotation.apply(q, pin[1] * scale, pin[2] * scale, pin[3] * scale)
    row[1], row[2], row[3], row[4] = x - px, y - py, z - pz, scale
    row[5], row[6], row[7], row[8] = q[2], q[3], q[4], q[1]
    return row
end

return Turns
