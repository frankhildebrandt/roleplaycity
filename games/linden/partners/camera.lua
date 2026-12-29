local pi, sin, cos, abs = math.pi, math.sin, math.cos, math.abs

-- Check the arc once. Do not turn towards a wall that would force the camera inside a participant.
local function clear(world, center, camera, turn)
    local rise, reach = 2*sin(camera.pitch), 2*cos(camera.pitch)
    local from = {x = center.x, y = center.ground+1.3, z = center.z}
    for i = 1, 4 do
        local yaw = camera.yaw + turn*i/4
        local eye = {x = from.x - sin(yaw)*reach, y = from.y + rise, z = from.z + cos(yaw)*reach}
        if world:trace(from, eye, 0.19) < 1 then return false end
    end
    return true
end

-- From directly behind either figure the hands are hidden. Prefer the nearer side of the pair.
local function turn(camera, player, center, world)
    if camera.first or camera.inside or not world then return end
    local angle = (camera.yaw + player.yaw + pi/2) % pi - pi/2
    if abs(angle) >= 1.12 then return 0 end
    local side = angle < 0 and -1.12 or 1.12
    if clear(world, center, camera, side-angle) then return side-angle end
    if abs(angle) < 0.25 and clear(world, center, camera, -side-angle) then return -side-angle end
end

-- Only a confirmed, visible pair can move the outside camera. Looking around takes over immediately.
return function(camera, player, avatar)
    local m, center = avatar.motion, avatar.pair
    if not center then camera.pair = nil return end
    local view = camera.pair
    if not view or view.start ~= center.start then
        view = {start = center.start, initial = camera.yaw, yaw = camera.yaw, pitch = camera.pitch,
            zoom = camera.zoom, turn = turn(camera, player, center, m.gait.terrain)}
        camera.pair = view
    end
    if camera.first or camera.yaw ~= view.yaw or camera.pitch ~= view.pitch or camera.zoom ~= view.zoom then
        view.turn = nil
    end
    if not view.turn then return end
    local weight = center.weight
    camera.yaw = (view.initial + weight*view.turn) % (2*pi)
    view.yaw = camera.yaw
    camera.height = m.eyeY + (1.51-m.eyeY)*weight
    return {x = m.x+(center.x-m.x)*weight, z = m.z+(center.z-m.z)*weight, ground = m.ground}
end
