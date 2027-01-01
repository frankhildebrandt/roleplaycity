local Lens = require("engine.client.lens")
local View = require("engine.client.mirror_view")
local Focus = {nearest = 0.3, face = 0.06}
local abs, max = math.abs, math.max

-- How far ahead a point lies, and how far to the right and up at a distance of one metre.
local function seen(camera, x, y, z)
    local lens = View.lens(camera, camera.fov, 16 / 9)
    local dx, dy, dz = x - camera.eye.x, y - camera.eye.y, z - camera.eye.z
    local function along(axis) return axis[1] * dx + axis[2] * dy + axis[3] * dz end
    local depth = along(lens.ahead)
    local d = max(depth, 1e-6)
    return depth, along(lens.right) / d, along(lens.up) / d, lens
end

-- The point of the world in this place of the window, from -1 to 1 in both directions, at this depth.
function Focus.point(camera, u, v, depth, aspect)
    local lens = View.lens(camera, camera.fov, aspect)
    local point = {}
    for i, axis in ipairs({"x", "y", "z"}) do
        point[axis] = camera.eye[axis] + depth * (lens.ahead[i] + u * lens.wide * lens.right[i] + v * lens.high * lens.up[i])
    end
    return point
end

-- The eyes look out of the front of a head, which is sharp before its middle is.
local function face(camera, avatar)
    local motion = avatar.motion
    if not motion or not motion.eyeY then return end
    local depth, u, v, lens = seen(camera, motion.x, motion.ground + motion.eyeY, motion.z)
    if depth > Focus.nearest and abs(u) < lens.wide and abs(v) < lens.high then
        return depth - Focus.face, u * u + v * v, {x = motion.x, y = motion.ground + motion.eyeY, z = motion.z}
    end
end

-- The own figure comes first, then whoever stands closest to the middle, then the surface there.
local function automatic(scene, camera, id)
    if scene.avatars[id] and scene.hidden ~= id then
        local own, _, head = face(camera, scene.avatars[id])
        if own then return own, head end
    end
    local best, nearest, place
    for other, avatar in pairs(scene.avatars) do
        local depth, aside, head = face(camera, avatar)
        if other ~= id and depth and (not best or aside < best) then best, nearest, place = aside, depth, head end
    end
    return nearest or Lens.focus(scene.world, camera, scene.avatars, id), place
end

-- The distance of the sharp plane and the point that is meant to be sharp, if there is one. A chosen point stays sharp while the camera moves around it.
function Focus.distance(wanted, scene, camera, id)
    local depth, place = wanted, nil
    if not wanted then depth, place = automatic(scene, camera, id)
    elseif type(wanted) == "table" then depth, place = seen(camera, wanted.x, wanted.y, wanted.z), wanted end
    return max(Focus.nearest, depth), place
end

-- The point below a place of the window, given as shares from its upper left corner. The renderer knows the distance in
-- the picture it has just drawn. The reference renderer does not and takes the first wall or person on the way.
function Focus.pick(scene, camera, at, id)
    local w, h = window.size()
    local u, v = 2 * at.x - 1, 1 - 2 * at.y
    local depth = scene.renderer:range()
    if not depth then
        local ray = {eye = camera.eye, target = Focus.point(camera, u, v, 1, w / h)}
        depth = Lens.focus(scene.world, {eye = ray.eye, target = ray.target, free = true}, scene.avatars, id)
            / math.sqrt(1 + (u * u * (w / h)^2 + v * v) * math.tan(math.rad(camera.fov) / 2)^2)
    end
    return Focus.point(camera, u, v, math.min(depth, 2000), w / h)
end

return Focus
