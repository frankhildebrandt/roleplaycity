local Pick = {}

local function skinned(part)
    return part.kind == 1 or part.kind == 16 or part.kind == 17
end

-- The skin behind a sleeve or collar in the very same pose.
local function underlay(preview)
    if not preview.underlay then
        local look = setmetatable({studio=true, hat=1, glasses=1, mask=1, hair=9}, {__index=preview.avatar.look})
        local _, parts = require("games.linden.character.wardrobe").fit(look)
        preview.underlay = parts
    end
    return preview.underlay
end

local function ready(preview)
    return preview.camera and preview.avatar.look and preview.avatar.look.picking
end

-- Invert the off-axis portrait projection and the exact model transform of the last frame.
function Pick.at(preview, x, y)
    local avatar, camera = preview.avatar, preview.camera
    if not ready(preview) then return end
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
            local t, index, a, b = part.mesh:pick(avatar.pose, ox,oy,oz, dx,dy,dz, limit, skinned(part))
            if t < limit then limit, face, u, v = t, index, a, b end
        end
        return face, u, v
    end

    local face, u, v = hit(avatar.parts)
    if not face then return end
    if face >= 0 then return face, u, v end
    if avatar.studio then return end

    -- Place the ink on the skin below, never on the garment's print.
    face, u, v = hit(underlay(preview))
    if face and face >= 0 then return face, u, v, true end
end

local function locate(parts, pose, face, u, v)
    for _, part in ipairs(parts) do
        if skinned(part) then
            local found, x, y, z, nx, ny, nz = part.mesh:locate(pose, face, u, v)
            if found then return x, y, z, nx, ny, nz end
        end
    end
end

-- The way back: where a stored anchor appears on the screen, optionally after turning the figure.
-- facing is 1 for skin square to the camera and negative on the far side. turn would bring it to the front.
function Pick.project(preview, face, u, v, yaw)
    if not ready(preview) then return end
    local avatar, camera = preview.avatar, preview.camera
    local x, y, z, nx, ny, nz = locate(avatar.parts, avatar.pose, face, u, v)
    if not x and not avatar.studio then x, y, z, nx, ny, nz = locate(underlay(preview), avatar.pose, face, u, v) end
    if not x then return end
    local motion = avatar.motion
    if yaw then camera = require("games.linden.tattoos.camera").turned(preview, yaw) end
    yaw = yaw or motion.yaw
    local c, s = math.cos(yaw), math.sin(yaw)
    local cp, sp = math.cos(camera.pitch), math.sin(camera.pitch)
    local scale = motion.scale
    local wx = (x*c+z*s)*scale + motion.x
    local wy = y*scale + motion.ground+motion.offset - camera.target + camera.distance*sp
    local wz = (z*c-x*s)*scale + motion.z + camera.distance*cp
    local depth = wy*sp + wz*cp
    if depth <= 0 then return end
    nx, nz = nx*c+nz*s, nz*c-nx*s
    local length = math.sqrt(wx*wx+wy*wy+wz*wz)
    return {
        x = camera.cx - wx/depth/camera.pixel, y = camera.cy - (wy*cp-wz*sp)/depth/camera.pixel,
        scale = scale/1000/depth/camera.pixel,
        facing = -(nx*wx+ny*wy+nz*wz)/length, turn = math.atan2(nx, -nz),
    }
end

return setmetatable(Pick, {__call = function(_, ...) return Pick.at(...) end})
