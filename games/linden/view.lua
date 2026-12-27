-- State for the device UI. The idle game view has no world labels or interaction prompts.
local Levels = require("games.linden.levels")
local pause = {name = "Pause", range = 0}

return function(client)
    local session, game, voice = client.session, client.game, client.voice
    local me = session.players[session.id]
    if not me then
        return {status = session.status, retry = session.closed or false, address = client.config.host}
    end
    client.camera.onBreak = Levels.onBreak(client.world, me) and not session:line()
    return {
        me = me, inbox = session.inbox, world = client.world, players = session.players,
        stamp = client.world.environment and client.world.environment.stamp,
        profileError = client.editor and client.editor.failure,
        location = client.hud.device and game.location(client.world, me), yaw = client.camera.yaw,
        mode = client.camera.onBreak and pause or game.voice and game.voice.modes[me.state.mode],
        muted = voice.muted, issue = voice.issue, active = voice.mic ~= nil,
        listening = voice:playing(0), talking = voice:level(nil), receiving = voice:level(0),
    }
end
