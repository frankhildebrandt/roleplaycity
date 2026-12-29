local Atlas = require("games.linden.island.atlas")

return function(client, game, capture)
    local me = game.spawn(1, "Frank")
    client.session.players, client.session.id, client.session.count = {me}, 1, 1
    window.resize(1080, 720)
    for _, group in ipairs(Atlas.groups) do
        for _, target in ipairs(group) do
            assert(game.action(client.world, me, {me}, "travel:" .. target.id))
            capture("insel-" .. target.id)
            assert(#client.scene.tiles.queue == 0 and not client.scene.horizon.required)
        end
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
    client.hud.map.group, client.hud.map.index = 3, 1
    capture("rp-orte")
    for index = 6, #Atlas.places, 5 do
        client.hud.map.index = index
        capture("rp-" .. Atlas.places[index].id)
    end
    client.hud.map.group, client.hud.map.index = 4, 1
    capture("gebaeude")
    client.hud.map.index = #Atlas.venues
    capture("wohnviertel")
    window.resize(560, 420)
    client.hud.map.group, client.hud.map.index = 2, 8
    capture("inselkarte-klein")
    client.hud.map.group, client.hud.map.index = 3, #Atlas.places
    capture("rp-orte-klein")
    client.hud:dismiss()
end
