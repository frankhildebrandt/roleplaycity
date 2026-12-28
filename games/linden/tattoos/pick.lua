-- Invert the off-axis portrait projection and the exact model transform of the last frame.
return function(preview, x, y)
    local avatar, camera = preview.avatar, preview.camera
    if not camera or not avatar.studio then return end
    local motion = avatar.motion
    local c, s = math.cos(motion.yaw), math.sin(motion.yaw)
    local cp, sp = math.cos(camera.pitch), math.sin(camera.pitch)
    local function localPoint(x, y, z)
        return (x*c-z*s)/motion.scale, y/motion.scale, (z*c+x*s)/motion.scale
    end
    local ox, oy, oz = localPoint(-motion.x, camera.target-camera.distance*sp-motion.ground-motion.offset,
                                  -camera.distance*cp-motion.z)
    local vertical = (camera.cy-y)*camera.pixel
    local dx, dy, dz = localPoint((camera.cx-x)*camera.pixel, sp+vertical*cp, cp-vertical*sp)
    local limit, face, u, v, kind = math.huge
    for _, part in ipairs(avatar.parts) do
        local t, index, a, b = part.mesh:pick(avatar.pose, ox,oy,oz, dx,dy,dz, limit)
        if t < limit then limit, face, u, v, kind = t, index, a, b, part.kind end
    end
    if face and face >= 0 and (kind == 1 or kind == 17) then return face, u, v end
end
