local function viewpoint(camera, player)
    local seated = player.state.sitting
    if seated and (not camera.seated or camera.lastFirst ~= camera.first) then
        camera.yaw = -player.yaw + (camera.first and 0 or 0.36)
        camera.pitch = camera.first and 0.07 or 0.2
    end
    camera.height = seated and 1.37 or 1.64
    camera.seated, camera.lastFirst = seated, camera.first
end

return {
    viewpoint = viewpoint,
    hud = require("games.linden.hud"),
    view = require("games.linden.view"),
    scenery = require("games.linden.scenery"),
    avatar = require("games.linden.avatar"),
    controls = require("games.linden.controls"),
    shadowSize = 2048,
    fov = 58, sky = 0x78bddd, horizon = 0xffefd0, sun = {-0.68, 1, 0.76},
}
