local Rotation = require("games.linden.character.ragdoll.rotation")
local Contacts = require("games.linden.character.ragdoll.contacts")
local Display = {}
local min, max, cos, sin, pi = math.min, math.max, math.cos, math.sin, math.pi
local fixed, collar = {"spine_02", "head"}, {"clavicle_l", "clavicle_r"}
local crouch = {spine_01 = -0.40, spine_03 = -0.21, neck_01 = 0.38, thigh_l = 1.29, thigh_r = 1.29,
                calf_l = -1.74, calf_r = -1.74, foot_l = 0.45, foot_r = 0.45}

-- Use a cubic ease with zero speed at both ends of a transition.
local function smooth(t)
    t = max(0, min(1, t))
    return t*t*(3-2*t)
end

-- Fold the legs beneath the torso before handing them back to the running gait. Cuffs keep the collarbones forward.
local function joints(rig, motion, rise)
    local gait, free = motion.gait, 1 - motion.arms.shackled.amount
    local pose = rig.pose
    local amount = rig.fold or 0
    local fold = smooth(rise/0.55)*amount
    local weight = 1 - smooth(rise/0.70)
    local unfold = weight + (1 - smooth((rise-0.55)/0.45) - weight)*amount
    for _, b in ipairs(rig) do
        local x, y, z, w = Rotation.relative(b.parent or rig, b)
        local angle = crouch[b.name]
        if b.arch then angle = angle - b.arch end
        if angle and amount > 0 then
            local u, v = sin(angle/2), cos(angle/2)
            local k = (u*x + v*w < 0 and -1 or 1)*(1-fold)
            pose:blend(b.name, x*k + u*fold, y*k, z*k, w*k + v*fold, unfold)
        else
            pose:blend(b.name, x, y, z, w, weight)
        end
    end
    local settle = weight*smooth(rig.steps/12)
    for _, name in ipairs(fixed) do pose:blend(name, 0, 0, 0, 1, settle) end
    for _, name in ipairs(collar) do pose:blend(name, 0, 0, 0, 1, settle*free) end
    local s, c = sin(gait.arch/2), cos(gait.arch/2)
    for _, leg in ipairs(gait.legs) do pose:blend(leg.ball, s, 0, 0, c, settle) end
end

-- Resolve residual solver error and support the blended pose on its lowest contact.
local function clearance(rig, motion, rise)
    local scale = rig.scale
    local c, s = cos(motion.yaw)*scale, sin(motion.yaw)*scale
    local base, lift = motion.offset + motion.ground, -math.huge
    local dx, dz = 0, 0
    for _, b in ipairs(rig) do
        for _, p in ipairs(b) do
            local x, y, z = rig.pose:point(b.name, (b.cx+p.x)/scale, (b.cy+p.y)/scale, (b.cz+p.z)/scale)
            x, y, z = motion.x + x*c + z*s, base + y*scale, motion.z + z*c - x*s
            for _, box in ipairs(rig.boxes) do
                local nx, ny, nz, d = Contacts.hit(box, x+dx, y, z+dz, p.radius)
                if ny == 1 then
                    lift = max(lift, d)
                elseif ny == 0 and not box.step then
                    dx, dz = dx + d*nx, dz + d*nz
                end
            end
            lift = max(lift, rig.floor(x+dx, z+dz) + p.radius - y)
        end
    end
    local function contact(u, v, w)
        local height = rig.floor(motion.x + dx + c*u + s*w, motion.z + dz + c*w - s*u)
        return height - base - v*scale
    end
    local sole = -math.huge
    for i, foot in ipairs(motion.gait.feet) do
        local x, y, z, u, v, w = foot:contacts(rig.pose, motion.gait.legs[i])
        sole = max(sole, contact(x, y, z), contact(u, v, w))
    end
    rig.shiftX, rig.shiftZ, rig.sole = dx, dz, sole
    lift = max(lift, sole)
    return lift >= 0 and lift or lift*smooth(rise/0.35)
end

-- Drive the original hierarchy so clothing, skin, hair and attachments share the same matrices.
function Display.apply(rig, motion, rise)
    if not rig.frozen or rise > 0 then joints(rig, motion, rise) end
    if rise >= 1 then return end
    local weight = 1 - smooth(rise)
    local hip = rig[1]
    local turn = (rig.yaw - motion.yaw + pi) % (2*pi) - pi
    motion.yaw = motion.yaw + turn*weight
    local c, s = cos(motion.yaw), sin(motion.yaw)
    motion.x = motion.x + (hip.x - hip.cx*c - hip.cz*s - motion.x)*weight
    motion.z = motion.z + (hip.z - hip.cz*c + hip.cx*s - motion.z)*weight
    motion.offset = motion.offset + (hip.y - hip.cy - motion.ground - motion.offset)*weight
    if not rig.frozen or rise > 0 then rig.lift = clearance(rig, motion, rise) end
    local support = 1 - smooth((rise-0.86)/0.14)
    motion.x, motion.z = motion.x + rig.shiftX*support, motion.z + rig.shiftZ*support
    motion.offset = motion.offset + max(rig.lift*support, rig.sole)
    local _, eye = rig.pose:point("eye_l", rig.pose:pivot("eye_l"))
    motion.eyeY = motion.offset + eye*motion.scale
    rig.frozen = rig.sleeping
end

return Display
