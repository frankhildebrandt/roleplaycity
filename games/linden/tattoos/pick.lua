-- Invert the off-axis portrait projection and the exact model transform of the last frame.
return function(preview, x, y)
    local avatar, camera = preview.avatar, preview.camera
    if not camera or not avatar.look or not avatar.look.picking then return end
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
    local function hit(parts)
        local limit, face, u, v = math.huge
        for _, part in ipairs(parts) do
            local skin = part.kind == 1 or part.kind == 16 or part.kind == 17
            local t, index, a, b = part.mesh:pick(avatar.pose, ox,oy,oz, dx,dy,dz, limit, skin)
            if t < limit then limit, face, u, v = t, index, a, b end
        end
        return face, u, v
    end

    local face, u, v = hit(avatar.parts)
    if not face then return end
    if face >= 0 then return face, u, v end
    if avatar.studio then return end

    -- Hit the skin behind a sleeve or collar in the very same pose, never the garment's print.
    if not preview.underlay then
        local look = setmetatable({studio=true, hat=1, glasses=1, mask=1, hair=9}, {__index=avatar.look})
        local _, parts = require("games.linden.character.wardrobe").fit(look)
        preview.underlay = parts
    end
    face, u, v = hit(preview.underlay)
    if face and face >= 0 then return face, u, v, true end
end
