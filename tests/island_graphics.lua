local Atlas = require("games.linden.island.atlas")

return function(client, game, capture)
    client.help = false
    local me = game.spawn(1, "Frank")
    client.session.players, client.session.id, client.session.count = {me}, 1, 1
    window.resize(1080, 720)
    for _, target in ipairs(Atlas.stops) do
        assert(game.action(client.world, me, {me}, "travel:" .. target.id))
        capture("insel-" .. target.id)
        assert(#client.scene.tiles.queue == 0 and not client.scene.horizon.required)
    end
    for _, plot in ipairs(Atlas.plots) do
        assert(game.action(client.world, me, {me}, "travel:" .. plot.id))
        capture("insel-" .. plot.id)
    end
    me.x, me.z, me.yaw = 1303, -2402, 0
    capture("seehaus")
    client.camera.first = true
    me.z = -2411
    client.camera.yaw = 1.1
    capture("seehaus-innen")
    client.camera.first = false
    assert(game.action(client.world, me, {me}, "travel:kai"))
    capture("zurueck")
    client:action("map")
    capture("inselkarte")
    window.resize(560, 420)
    client.map.group, client.map.index = 2, 8
    capture("inselkarte-klein")
    client.map:cancel()
end
