local Protocol = require("engine.protocol")

-- State for the HUD and device UI.
return function(client)
    local session, game, voice = client.session, client.game, client.voice
    local editor = client.editor
    local me = session.players[session.id]
    if not me then
        return {status = session.status, retry = session.closed or false, address = client.config.host}
    end
    local admin = session.inbox and session.inbox.admin
    me.keys = session.inbox and session.inbox.cars.keys
    return {
        me = me, inbox = session.inbox, packages = session.packages, world = client.world, players = session.players,
        online = session.count, traffic = session.traffic,
        stamp = client.world.environment and client.world.environment.stamp,
        -- How far the notice of a restart moves what else stands in the upper left corner.
        lowered = session.restartAt and 28,
        profileError = editor and editor.failure,
        canShop = editor and editor.economy and editor.profile and editor.profile.created and not editor.active,
        location = (client.hud.device or admin and admin.debug) and game.location(client.world, me),
        scene = client.scene, renderer = client.scene and client.scene.renderer, avatars = client.scene and client.scene.avatars,
        yaw = client.camera.yaw, camera = client.camera,
        mode = game.voice and game.voice.modes[me.state.mode],
        muted = voice.muted, issue = voice.issue, active = voice:transmitting(),
        radio = voice.input ~= nil and voice.input.line == Protocol.radio,
        automatic = voice.threshold ~= nil, silenced = client.silenced or client.microphoneOff or false,
        listening = voice:playing(0), talking = voice:level(nil), receiving = voice:level(0),
    }
end
