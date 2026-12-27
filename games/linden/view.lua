local Motion = require("games.linden.character.motion")
local verbs = {sit = "Hinsetzen", stand = "Aufstehen", open = "Tür öffnen", close = "Tür schließen"}

local function nameplates(client, me)
    local result = {}
    local camera, renderer = client.camera, client.scene.renderer
    for id, actor in pairs(client.actors.visible) do
        if id ~= me.id then
            local eyes = Motion.eyeHeight(tonumber(actor.state.look:sub(1, 1)), actor.state.sitting)
            local head = {x = actor.x, y = eyes + 0.21, z = actor.z}
            local x, y, depth = renderer:project(head.x, head.y, head.z)
            if depth > 0 and depth < 22 and client.world:trace(camera.eye, head) == 1 then
                result[#result + 1] = {
                    id = id, x = x, y = y, depth = depth, name = actor.name,
                    speaking = client.voice:playing(id), waving = actor.state.wave > 0,
                }
            end
        end
    end
    return result
end

-- This is the complete data contract of the HUD, including future HTML renderers.
return function(client)
    local game, session, world = client.game, client.session, client.world
    local me = client.actors.visible[session.id]
    if not me then
        return {status = session.status, retry = session.closed or false, address = client.config.host}
    end
    local verb = game.interaction(world, session.players[me.id], session.players)
    local voice = game.voice and game.voice.modes[me.state.mode]
    local editor = client.editor
    return {
        notice = editor and editor.untilTime and clock.now() < editor.untilTime and editor.message,
        name = me.name, location = game.location(world, me), count = session.count,
        labels = nameplates(client, me), help = client.help, firstPerson = client.camera.first,
        interact = verbs[verb],
        voice = voice and {
            label = voice.name, distance = voice.range, active = client.voice.mic ~= nil,
            muted = client.voice.muted, issue = client.voice.issue,
        },
    }
end
