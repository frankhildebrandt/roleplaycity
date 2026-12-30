local Atlas = require("games.linden.island.atlas")

return function(client, game, capture)
    local me = game.spawn(1, "Frank")
    client.session.players, client.session.id, client.session.count = {me}, 1, 1
    window.resize(1080, 720)
    for _, island in ipairs(Atlas.islands) do
        me.x, me.z = island.port.x, island.port.z
        for _, category in ipairs(island.groups) do
            for _, target in ipairs(category.targets) do
                assert(game.action(client.world, me, {me}, "travel:" .. target.id))
                capture("insel-" .. target.id)
                assert(#client.scene.tiles.queue == 0 and not client.scene.horizon.required)
            end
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
    local map = client.hud.map
    local function categories(suffix)
        for group, category in ipairs(map.island.groups) do
            map.group, map.index = group, #category.targets
            capture("karte-" .. category.id .. suffix)
        end
    end
    categories("")
    window.resize(560, 420)
    categories("-klein")
    client.hud:dismiss()
end
