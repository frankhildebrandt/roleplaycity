-- Look through the gap between the front seats, or out of a window on the bus.
local function direction(spec, index, first)
    if not first then return 0, 0.22 end
    if spec and spec.cycle then return 0, 0.035 end
    if index == 1 then return 0, 0.30 end
    local seat = spec and spec.seats[index]
    if not seat or seat.z == spec.seatZ or seat.x == 0 then return 0, 0.16 end
    local yaw = seat.x < 0 and 0.55 or -0.55
    if spec.saloon and math.abs(seat.x) > 0.7 then yaw = -yaw end
    return yaw, 0.16
end

-- Preserve the user's look direction through bends. Reset only on changing place or perspective.
return function(camera, state, motion)
    local car = motion.vehicle
    local spec = car and car.spec
    local index = state.seat or 1
    if camera.car ~= state.car or camera.placeIndex ~= index or camera.lastFirst ~= camera.first then
        local yaw, pitch = direction(spec, index, camera.first)
        camera.yaw, camera.pitch, camera.approach = yaw-motion.yaw, pitch, nil
    else
        camera.yaw = (camera.yaw + camera.driverYaw - motion.yaw) % (2 * math.pi)
    end
    camera.driverYaw, camera.car, camera.placeIndex = motion.yaw, state.car, index
    camera.lastFirst, camera.seated = camera.first, nil
    camera.extra, camera.rise, camera.height = spec and spec.cycle and 1.1 or 2.8, 1.95, motion.eyeY
    if not car or not motion.eyeX then return motion end
    if camera.first then return {x = motion.eyeX, ground = motion.ground, z = motion.eyeZ} end
    local eyes = {x = motion.eyeX, y = motion.ground+motion.eyeY, z = motion.eyeZ}
    if spec.cycle then
        return {x = motion.x, z = motion.z, ground = motion.ground, insideEye = eyes}
    end
    camera.height = math.max(1.28, spec.height*0.88)
    camera.extra = 2.8 + math.max(0, spec.halfLength-2)*1.7
    camera.rise = math.max(1.95, spec.height + 0.3)
    return {x = car.x, z = car.z, ground = car.y, chaseLimit = spec.halfLength+0.35, insideEye = eyes}
end
