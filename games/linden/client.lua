-- Move with the seated avatar. Apply the turn incrementally so mouse input stays responsive.
local function viewpoint(camera, player, avatar)
    local motion = avatar.motion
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
    return motion
end

return {
    snap = function(previous, current) return previous.sitting ~= current.sitting end,
    viewpoint = viewpoint,
    hud = require("games.linden.hud"),
    editor = require("games.linden.editor"),
    view = require("games.linden.view"),
    scenery = require("games.linden.scenery"),
    avatar = require("games.linden.avatar"),
    controls = require("games.linden.controls"),
    shadowSize = 2048,
    fov = 58, sky = 0x78bddd, horizon = 0xffefd0, sun = {-0.68, 1, 0.76},
}
