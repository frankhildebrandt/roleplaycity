local Atlas = require("games.linden.island.atlas")
local venue = require("games.linden.character.venues")
local ladderCamera = require("games.linden.walkways.camera")
local partnerCamera = require("games.linden.partners.camera")
local Game = require("games.linden")

local function arrive(camera, player)
    camera.yaw, camera.pitch = -player.yaw, 0.095
    camera.approach = nil
    for _, stop in pairs(Atlas.targets) do
        if (stop.x - player.x)^2 + (stop.z - player.z)^2 < 9 then
            camera.pitch = stop.pitch or (stop.origin and -0.035) or camera.pitch
            if stop.origin and stop.pitch and stop.distance > 2 then
                camera.approach = {x = player.x, z = player.z, distance = stop.distance - 2,
                                   tilt = stop.pitch, pitch = stop.pitch, yaw = camera.yaw}
            end
            break
        end
    end
end

-- Ease down from the roofline as the player walks. Manual camera input takes priority.
local function approach(camera, motion)
    local path = camera.approach
    if path.pitch ~= camera.pitch or path.yaw ~= camera.yaw then
        camera.approach = nil
        return
    end
    local walked = math.sqrt((motion.x - path.x)^2 + (motion.z - path.z)^2)
    local t = math.min(1, walked / path.distance)
    path.pitch = path.tilt + (0.095 - path.tilt) * t*t*(3 - 2*t)
    camera.pitch = path.pitch
    if t >= 1 then camera.approach = nil end
end

-- Stay above the feet while a waiting figure moves its hips from one leg to the other.
local function steady(motion)
    local sway = motion.sway or 0
    if sway == 0 then return motion end
    return {x = motion.x - math.cos(motion.yaw) * sway, z = motion.z + math.sin(motion.yaw) * sway, ground = motion.ground}
end

-- Move with the seated avatar. Apply the turn incrementally so mouse input stays responsive.
local function viewpoint(camera, player, avatar)
    local motion = avatar.motion
    if camera.lastX and (camera.lastX - player.x)^2 + (camera.lastZ - player.z)^2 > 12^2 then
        arrive(camera, player)
    elseif camera.approach then
        approach(camera, motion)
    end
    camera.lastX, camera.lastZ = player.x, player.z
    if player.state.car then
        local car = motion.vehicle
        if camera.car ~= player.state.car or camera.placeIndex ~= player.state.seat or camera.lastFirst ~= camera.first then
            camera.yaw, camera.pitch = -motion.yaw, camera.first and 0.16 or 0.22
            local seat = car and car.spec.seats[player.state.seat or 1]
            if camera.first and seat and seat.z > car.spec.seatZ then
                local angle = math.abs(seat.x) > 0.7 and 0.55 or -0.55
                camera.yaw = camera.yaw + (seat.x < 0 and -angle or seat.x > 0 and angle or 0)
            end
            camera.approach = nil
        else
            camera.yaw = (camera.yaw + camera.driverYaw - motion.yaw) % (2 * math.pi)
        end
        camera.driverYaw, camera.car, camera.placeIndex = motion.yaw, player.state.car, player.state.seat
        camera.lastFirst, camera.seated = camera.first, nil
        camera.extra, camera.rise = car and car.spec.cycle and 1.1 or 2.8, 1.95
        camera.height = motion.eyeY
        if camera.first and motion.eyeX then
            return {x = motion.eyeX, ground = motion.ground, z = motion.eyeZ}
        elseif car and not car.spec.cycle and not camera.first then
            local spec = car.spec
            camera.height = math.max(1.28, spec.height*0.88)
            camera.extra = 2.8 + math.max(0, spec.halfLength-2)*1.7
            camera.rise = math.max(1.95, spec.height + 0.3)
            return {x = car.x, z = car.z, ground = car.y, chaseLimit = spec.halfLength+0.35,
                    insideEye = {x = motion.eyeX, y = motion.ground+motion.eyeY, z = motion.eyeZ}}
        end
        return motion
    end
    camera.car, camera.extra, camera.rise = nil, nil, nil
    ladderCamera(camera, player.state, motion)
    if player.state.sitting then
        if not camera.seated or camera.lastFirst ~= camera.first then
            local target = -player.yaw + (camera.first and 0 or 0.36)
            camera.seatTurn = (target - camera.yaw + math.pi) % (2 * math.pi) - math.pi
            camera.seatTilt = (camera.first and 0.07 or 0.2) - camera.pitch
            camera.seated = 0
        end
        local delta = motion.seated - camera.seated
        camera:look(camera.seatTurn * delta, camera.seatTilt * delta, 0)
        camera.seated = motion.seated
    else
        camera.seated = nil
    end
    camera.height, camera.lastFirst = motion.eyeY, camera.first
    return partnerCamera(camera, player, avatar) or steady(motion)
end

return {
    preview = require("games.linden.environment").preview(17),
    snap = function(previous, current)
        return previous.sitting ~= current.sitting or previous.bed ~= current.bed or previous.car ~= current.car
            or previous.seat ~= current.seat or previous.climb ~= current.climb
    end,
    gestures = require("games.linden.gestures"),
    locker = function(me) return require("games.linden.duty.rooms").at(me) end,
    viewpoint = viewpoint,
    hud = require("games.linden.hud"),
    pushToTalk = function() return input.down(string.byte("V")) end,
    editor = require("games.linden.editor"),
    editorAt = function(world, me, session)
        local studios = require("games.linden.tattoos.studios")
        if studios.clinic(me) and studios.ready(me) then return true end
        return (studios.at(me) or session.managed and venue(me))
            and not Game.interaction(world, me, session.players)
    end,
    settings = require("games.linden.settings"),
    sound = require("games.linden.sound"),
    view = require("games.linden.view"),
    look = require("games.linden.environment.look").at,
    scenery = require("games.linden.scenery"),
    avatar = require("games.linden.avatar"),
    arrange = require("games.linden.partners.pose"),
    controls = require("games.linden.controls"),
    shadowSize = 2048,
    fov = 58, sky = 0x6ab2de, horizon = 0xf6e8d0, sun = {-0.68, 1, 0.76}, farPlane = 7000,
}
