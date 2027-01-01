local sqrt, min = math.sqrt, math.min
local Body = {}
local hands = {"hand_", "middle_01_", "middle_03_", "index_03_", "thumb_03_"}

local function minus(a, b)
    return {a[1] - b[1], a[2] - b[2], a[3] - b[3]}
end

local function dot(a, b)
    return a[1] * b[1] + a[2] * b[2] + a[3] * b[3]
end

local function unit(a)
    local length = sqrt(dot(a, a))
    return {a[1] / length, a[2] / length, a[3] / length}, length
end

local function cross(a, b)
    return {a[2] * b[3] - a[3] * b[2], a[3] * b[1] - a[1] * b[3], a[1] * b[2] - a[2] * b[1]}
end

-- Axes of one part of the trunk, which the waist turns against the other one.
local function trunk(f, left, right, base, top)
    local origin = {f:near(base)}
    local across = unit(minus({f:near(right)}, {f:near(left)}))
    local up, height = unit(minus({f:near(top)}, origin))
    return {origin = origin, across = across, up = up, ahead = unit(cross(across, up)), height = height}
end

-- Distance from the axis of the trunk, as a multiple of its half width and depth.
local function around(part, point, scale)
    local p = minus(point, part.origin)
    local height = dot(p, part.up)
    if height < -0.1 * scale or height > 0.85 * part.height then return 9 end
    return sqrt((dot(p, part.across) / 0.15)^2 + (dot(p, part.ahead) / 0.105)^2) / scale
end

-- Keep both hands out of the trunk, the head and each other. Clapping palms may touch.
function Body.clear(f, label)
    local scale = f.motion.scale
    local chest = trunk(f, "upperarm_l", "upperarm_r", "spine_03", "neck_01")
    local hips = trunk(f, "thigh_l", "thigh_r", "pelvis", "spine_03")
    local lx, ly, lz = f:near("eye_l")
    local rx, ry, rz = f:near("eye_r")
    local _, _, neck = f:near("head")
    local head = {(lx + rx) / 2, (ly + ry) / 2 + 0.02, 0.45 * (lz + rz) / 2 + 0.55 * neck}
    local points = {l = {}, r = {}}
    for side, list in pairs(points) do
        for i, name in ipairs(hands) do
            local p = {f:near(name .. side)}
            list[i] = p
            assert(min(around(chest, p, scale), around(hips, p, scale)) > 1.25, label .. ": hand in the body")
            local off = minus(p, head)
            assert(sqrt(dot(off, off)) > 0.105 * scale, label .. ": hand in the head")
        end
    end
    for _, a in ipairs(points.l) do
        for _, b in ipairs(points.r) do
            local gap = minus(a, b)
            assert(dot(gap, gap) >= 0.006^2, label .. ": hands in each other")
        end
    end
end

-- Hands and head never jump or stop dead between two frames. Returns the samples for the next call.
function Body.smooth(f, before, dt, label)
    local now = {}
    for _, joint in ipairs({"middle_03_l", "middle_03_r", "eye_r"}) do
        local last, place = before and before[joint], {f:near(joint)}
        local step = last and minus(place, last.place)
        if last and last.step then
            local jerk = minus(step, last.step)
            assert(dot(step, step) < (10.5 * dt)^2, label .. ": " .. joint .. " jumps")
            assert(dot(jerk, jerk) < 0.045^2, label .. ": " .. joint .. " changes its pace abruptly")
        end
        now[joint] = {place = place, step = step}
    end
    return now
end

return Body
