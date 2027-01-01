local Rotation = require("games.linden.character.ragdoll.rotation")
local Joint = require("games.linden.character.ragdoll.joint")
local Collision = require("engine.world.collision")
local Levels = require("games.linden.levels")
local Contacts = {}
local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt

-- Give a thin wall a solid back on the side opposite the actor. A sprinting foot can
-- already straddle its centre when the fall starts, and the nearest face would pull it through.
local function barrier(rig, box, base)
    if box.step or box.h < 1.8 or base > rig.y+0.20 or base+box.h < rig.y+1.4 then return box end
    local c, s = box.cos or 1, box.sin or 0
    local x, z = rig.x-box.x, rig.z-box.z
    local u, v = x*c-z*s, z*c+x*s
    local w, d = box.w, box.d
    if w >= 2*d and abs(u) <= w/2 and abs(v) > d/2 then
        local back = v > 0 and -1 or 1
        x, z, d = s*back, c*back, d+2
    elseif d >= 2*w and abs(v) <= d/2 and abs(u) > w/2 then
        local back = u > 0 and -1 or 1
        x, z, w = c*back, -s*back, w+2
    else
        return box
    end
    return {x = box.x+x, y = base-1, z = box.z+z, w = w, h = box.h+1, d = d, cos = c, sin = s}
end

-- Filter the shared grid once near the actor. A box can span several cells.
function Contacts.nearby(rig, layer)
    local x, y, z, seen = rig[1].x, rig[1].y, rig[1].z, {}
    rig.boxes = {}
    if not layer or not layer.grid then return end
    layer.grid:visit(x - 3, z - 3, x + 3, z + 3, function(cell)
        for _, solid in ipairs(cell.solids) do
            local box = layer.poses and layer.poses[solid] or (not (layer.open and layer.open[solid.id]) and solid)
            local base = box and (box.y or 0)
            if box and not seen[box] and base < y+1.6 and base+box.h > y-1.6 and Collision.overlaps(box, x, z, 2.2) then
                rig.boxes[#rig.boxes + 1] = barrier(rig, box, base)
                seen[box] = true
            end
        end
    end)
end

-- A return flight switches levels at the centre rail. Sample the actor's side of the stairs.
function Contacts.floor(layer, ground, x0, z0)
    if not layer then return function() return ground end end
    if layer.terrain and layer.terrain.sampler then
        local height = layer.terrain.sampler()
        if not layer.level then return height end
        local start = Levels.rise(layer.objects, layer.level, x0, z0)
        return function(x, z)
            local rise = Levels.rise(layer.objects, layer.level, x, z)
            if (rise-start)^2 > (x-x0)^2 + (z-z0)^2 + 0.04 then rise = start end
            return height(x, z) + rise
        end
    end
    return function(x, z) return layer:height(x, z) end
end

-- Cache each contact's starting point so friction can oppose this step's tangential motion.
function Contacts.start(b, boxes)
    local count, r = 0, b.reach
    for _, box in ipairs(boxes) do
        local base = box.y or 0
        if base < b.y+r and base+box.h > b.y-r and Collision.overlaps(box, b.x, b.z, r) then
            count = count + 1
            b.boxes[count] = box
        end
    end
    b.count, b.supported = count, false
    for _, p in ipairs(b) do
        local x, y, z = Rotation.vector(b, p.x, p.y, p.z)
        p.ox, p.oy, p.oz = b.x+x, b.y+y, b.z+z
    end
end

-- Resolve penetration along the contact normal and cap sliding friction by the normal impulse.
local function push(p, nx, ny, nz, depth)
    local b = p.bone
    local x, y, z = p.wx-b.x, p.wy-b.y, p.wz-b.z
    local u, v, w = p.wx-p.ox, p.wy-p.oy, p.wz-p.oz
    local dot, arm = u*nx + v*ny + w*nz, x*nx + y*ny + z*nz
    u, v, w = u-dot*nx, v-dot*ny, w-dot*nz
    local mass = b.invMass + b.invInertia*(x*x + y*y + z*z)
    if ny == 1 then b.supported = true end
    local force = min(depth, 0.06) / (mass - b.invInertia*arm*arm)
    local friction = min(1/mass, (b.friction or 0.64)*force / sqrt(u*u + v*v + w*w + 1e-14))
    Joint.push(b, x, y, z, force*nx - friction*u, force*ny - friction*v, force*nz - friction*w)
end

-- Return the closest face of the expanded box, including stair treads and undersides.
function Contacts.hit(box, px, py, pz, radius)
    local y = py - (box.y or 0) - box.h/2
    local dy = box.h/2 + radius - abs(y)
    if dy <= 0 then return end
    local c, s = box.cos or 1, box.sin or 0
    local dx, dz = px - box.x, pz - box.z
    local x, z = dx*c - dz*s, dz*c + dx*s
    dx, dz = box.w/2 + radius - abs(x), box.d/2 + radius - abs(z)
    if min(dx, dz) <= 0 then return end
    if dy <= min(dx, dz) then
        return 0, y < 0 and -1 or 1, 0, dy
    elseif dx < dz then
        if x < 0 then c, s = -c, -s end
        return c, 0, -s, dx
    else
        if z < 0 then c, s = -c, -s end
        return s, 0, c, dz
    end
end

-- Distribute self-contact between unconnected limbs. Cuffs lead the arms clear of the body and back.
local function separate(pair)
    local p, q, d = pair[1], pair[2], pair[3]
    if p.bone.slack then return end
    local x, y, z = p.wx-q.wx, p.wy-q.wy, p.wz-q.wz
    local r = x*x + y*y + z*z
    if r >= d*d or r < 1e-12 then return end
    local a, b = p.bone, q.bone
    local ax, ay, az = p.wx-a.x, p.wy-a.y, p.wz-a.z
    local bx, by, bz = q.wx-b.x, q.wy-b.y, q.wz-b.z
    local mass = a.invMass + b.invMass + a.invInertia*(ax*ax + ay*ay + az*az) + b.invInertia*(bx*bx + by*by + bz*bz)
    local k = (d/sqrt(r) - 1)/mass
    Joint.push(a, ax, ay, az, k*x, k*y, k*z)
    Joint.push(b, bx, by, bz, -k*x, -k*y, -k*z)
end

-- Recompute the lever arms after each pass through the joint constraints.
function Contacts.solve(rig)
    for _, b in ipairs(rig) do
        for _, p in ipairs(b) do
            local x, y, z = Rotation.vector(b, p.x, p.y, p.z)
            p.wx, p.wy, p.wz = b.x+x, b.y+y, b.z+z
            local depth = rig.floor(p.wx, p.wz) + p.radius - p.wy
            if depth > 0 then push(p, 0, 1, 0, depth) end
            for i = 1, b.count do
                local nx, ny, nz, d = Contacts.hit(b.boxes[i], p.wx, p.wy, p.wz, p.radius)
                if nx then push(p, nx, ny, nz, d) end
            end
        end
    end
    for _, pair in ipairs(rig.pairs) do separate(pair) end
end

return Contacts
