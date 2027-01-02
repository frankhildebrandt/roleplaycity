local Chase = require("games.linden.vehicles.chase")
local Chassis = require("games.linden.vehicles.chassis")
local Seating = require("games.linden.vehicles.seating")
local Atlas = require("games.linden.island.atlas")
local ladderCamera = require("games.linden.walkways.camera")
local Gamepad = require("games.linden.gamepad")
local Levels = require("games.linden.levels")
local Combat = require("games.linden.combat.control")
local WaterView = require("games.linden.diving.view")
local Raid = require("games.linden.robbery.inbox")
local watch = require("games.linden.trade.watch")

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

-- Stay above the feet while a waiting or dancing figure moves its hips, and on the straight path while a drunk one
-- strays from it.
local function steady(motion)
    local x, z = motion.strayX or 0, motion.strayZ or 0
    if x == 0 and z == 0 then return motion end
    return {x = motion.x - x, z = motion.z - z, ground = motion.ground}
end

-- Follow a sliding car on its way and give speed more room. Only the change of the swing turns the camera, so the mouse
-- keeps its say.
local function chase(camera, car)
    local swing = camera.first and 0 or Chase.swing(car)
    camera.yaw = (camera.yaw + swing - (camera.swing or 0)) % (2 * math.pi)
    camera.swing = swing
    local fall
    camera.widen, fall = Chase.pull(car)
    camera.extra = camera.extra + fall
end

-- Look at the middle of the body, which stays steady while a car rolls over its roof.
local function middle(car)
    if not car.tumbling then return {x = car.x, z = car.z, ground = Chassis.bodyY(car)} end
    local half = car.spec.height / 2
    local x, y, z = Chassis.mount(car, car.pitch, car.roll, 0, half, 0)
    return {x = x, z = z, ground = y - half}
end

-- Look out of the own seat while the car rolls over.
local function head(car, seat, height)
    local place = Seating.place(car, seat)
    local x, y, z = Chassis.mount(car, car.pitch, car.roll, place.x, place.y + height, place.z)
    return {x = x, z = z, ground = y - height}
end

-- Move with the seated avatar. Apply the turn incrementally so mouse input stays responsive.
-- From outside the camera follows the car, while the person turns around to get in.
local function heading(camera, motion)
    return motion.passage and not camera.first and motion.passage.car.yaw or motion.yaw
end

local function viewpoint(camera, player, avatar)
    local motion = avatar.motion
    if camera.lastX and (camera.lastX - player.x)^2 + (camera.lastZ - player.z)^2 > 12^2 then
        arrive(camera, player)
    elseif camera.approach then
        approach(camera, motion)
    end
    camera.lastX, camera.lastZ = player.x, player.z
    camera.submerged, camera.sight, camera.widen = nil, nil, nil
    Combat.shoulder(camera, player.state, clock.now())
    if player.state.car then
        local yaw = heading(camera, motion)
        if camera.car ~= player.state.car or camera.lastFirst ~= camera.first then
            camera.yaw, camera.pitch, camera.swing = -yaw, camera.first and 0.035 or 0.22, nil
            camera.approach = nil
        elseif not (motion.vehicle and motion.vehicle.tumbling) then
            camera.yaw = (camera.yaw + camera.driverYaw - yaw) % (2 * math.pi)
        end
        camera.driverYaw, camera.car = yaw, player.state.car
        local car = motion.vehicle
        camera.lastFirst, camera.seated = camera.first, nil
        camera.extra, camera.rise = 2.8, 1.95
        camera.height = motion.passage and motion.eyeY or 1.28
        if car and car.spec.cycle then
            camera.height, camera.extra = motion.eyeY, 1.1
            if camera.first and motion.eyeX then
                return {x = motion.eyeX, ground = motion.ground, z = motion.eyeZ}
            end
        elseif car and not camera.first then
            local spec = car.spec
            camera.height = math.max(1.28, spec.height*0.88)
            camera.extra = 2.8 + math.max(0, spec.halfLength-2)*1.7
            camera.rise = math.max(1.95, spec.height + 0.3)
            chase(camera, car)
            return middle(car)
        elseif car and car.tumbling then
            chase(camera, car)
            return head(car, player.state.seat, camera.height)
        end
        if car then chase(camera, car) end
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
    if motion.swimming then return WaterView.anchor(camera, motion, player) end
    if camera.first and motion.eyeX then return {x = motion.eyeX, ground = motion.ground, z = motion.eyeZ} end
    return steady(motion)
end

-- What the buttons mean on foot also depends on what others want: the way out of a robbery and the answer to somebody who
-- asks for a trade.
local function standing(me, inbox)
    local stance = Gamepad.stance(me)
    if not inbox then return stance end
    if (stance == "foot" or stance == "stop") and Raid.concerns(inbox, me.state) then stance = "bound" end
    return (inbox.trade and not inbox.trade.open and "asked " or "") .. stance
end

-- Called at the start of every frame. Show or close the table of a trade and tell the gamepad what its buttons mean right now.
local function handheld(client, dt)
    local session = client.session
    local me = session.players[session.id]
    watch(client)
    local pause = client.pause and client.pause.page
    if session.inbox and session.inbox.paused and not pause then return Gamepad.update("asleep", nil, dt) end
    local modal = not me or not me.state or session.closed or pause or client.hud and client.hud.device
    for _, view in ipairs({"settings", "gestures", "editor"}) do modal = modal or client[view] and client[view].active end
    if modal or client.photos and client.photos.mode then return Gamepad.update("menu", nil, dt) end
    local car = me.state.car and client.world.vehicles and client.world.vehicles.list[me.state.car]
    if car and car.driver == me.id then return Gamepad.update("wheel", car, dt) end
    Gamepad.update(standing(me, session.inbox), nil, dt)
end

return {
    preview = require("games.linden.environment").preview(17),
    snap = function(previous, current)
        return previous.sitting ~= current.sitting or previous.bed ~= current.bed or previous.car ~= current.car
            or previous.climb ~= current.climb
    end,
    gestures = require("games.linden.gestures"),
    locker = function(me) return require("games.linden.duty.rooms").at(me) end,
    viewpoint = viewpoint,
    -- Ceilings and walls of an upper storey only exist in its own view of the world.
    storey = function(world, player) return Levels.view(world, player.state and player.state.floor) end,
    hud = require("games.linden.hud"),
    pushToTalk = function() return input.down(string.byte("V")) end,
    -- The physical key left of X, labelled Y on German keyboards and Z on American ones.
    pushToRadio = function() return input.down(string.byte("Z")) end,
    editor = require("games.linden.editor"),
    service = require("games.linden.service").at,
    settings = require("games.linden.settings"),
    photos = require("games.linden.photos"),
    pause = require("games.linden.pause"),
    sound = require("games.linden.sound"),
    view = require("games.linden.view"),
    packages = require("games.linden.packages.runtime"),
    look = WaterView.look, lightning = require("games.linden.environment.lightning").at,
    fronts = require("games.linden.environment.view").fronts,
    rainbow = require("games.linden.environment.view").rainbow,
    milkyWay = require("games.linden.environment.night").milkyWay,
    mood = require("games.linden.environment.mood").numbers,
    vision = require("games.linden.influence.vision"),
    scenery = require("games.linden.scenery"),
    avatar = require("games.linden.avatar"),
    controls = require("games.linden.controls"), handheld = handheld,
    shadowSize = 2048,
    fov = 58, sky = 0x6ab2de, horizon = 0xf6e8d0, sun = {-0.68, 1, 0.76}, farPlane = 7000,
}
