-- check3d polizeiarbeit [NAME]. Cuffs, ties, ankle monitors and barriers from several sides go to build/polizeiarbeit.
-- A part of a name only takes the pictures with it.
local Actors = require("engine.client.actors")
local Scenes = require("tests.render_scenes")
local Templates = require("games.linden.editor.templates")
local looks = {5, 2}
local views = {front = 2.75, side = 1.75, back = 0.45}

local function shot(client, name, view, pose)
    if arg[3] and not name:find(arg[3], 1, true) then return end
    local me = client.session.players[1]
    local state, now = me.state, 100
    state.cuffs, state.tie, state.monitor, state.sitting = pose.cuffs, pose.tie, pose.monitor, pose.sitting or false
    me.speed = pose.speed or 0
    local x, z = me.x, me.z
    client.actors, client.scene.avatars = Actors.new(client.style.snap), {}
    client.camera.yaw, client.camera.pitch, client.camera.zoom = view - me.yaw, pose.pitch or 0.10, pose.zoom or 2.35
    for i = 1, pose.frames or 50 do
        me.x, me.z = me.x - math.sin(me.yaw) * me.speed / 60, me.z - math.cos(me.yaw) * me.speed / 60
        client.actors:update(client.session.players, 1 / 60)
        client:render(now, i == (pose.frames or 50) and ("build/polizeiarbeit/%s.png"):format(name) or nil)
        now = now + 1 / 60
    end
    me.x, me.z, me.speed = x, z, 0
end

return function(client, game)
    os.ensureDirectory("build/polizeiarbeit")
    Scenes.resize(560, 700)
    Scenes.start(client, game)
    for _, item in ipairs(Scenes.list) do if item.name == "kai-mittag" then Scenes.enter(client, game, item) end end
    client.style.viewpoint = nil
    client.hud.present = function() end
    local me = client.session.players[1]
    for body, look in ipairs(looks) do
        me.state.look = Templates.codes[look]
        for view, yaw in pairs(views) do
            shot(client, ("vorne-%d-%s"):format(body, view), yaw, {cuffs = 1})
            shot(client, ("hinten-%d-%s"):format(body, view), yaw, {cuffs = 2})
        end
        shot(client, ("gehen-%d"):format(body), views.side, {cuffs = 2, speed = 1.3, frames = 70})
        Scenes.resize(1120, 1400)
        for tie, article in ipairs({"kabelbinder", "seil"}) do
            for view, yaw in pairs({back = 0.25, side = 1.35}) do
                shot(client, ("%s-%d-%s"):format(article, body, view), yaw, {cuffs = 2, tie = tie, pitch = 0.25, zoom = 1.3})
            end
            shot(client, ("%s-%d-weit"):format(article, body), 0.25, {cuffs = 2, tie = tie, zoom = 5, speed = 1.3})
        end
        for monitor = 1, 2 do
            shot(client, ("fussfessel-%d-%d"):format(body, monitor), 3.9, {monitor = monitor, pitch = 0.15, zoom = 2.6, frames = 63})
        end
        Scenes.resize(560, 700)
    end
    for kind = 1, 3 do client.world.barriers:put(kind, kind, me.x + 1.9 * kind - 3.8, me.z - 1.6, 0) end
    Scenes.resize(1000, 620)
    shot(client, "absperrung", 0.35, {pitch = 0.16, zoom = 4.5})
    client.world.barriers:clear()
    print("PASS polizeiarbeit")
end
