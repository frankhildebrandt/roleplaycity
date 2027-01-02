-- Usage: check3d auftragsbrett. The board of Bulkhead Freight by day and night, and parcels in the hands and on the ground.
local Board = require("games.linden.errands.board")
local Templates = require("games.linden.editor.templates")

return function(client, game)
    assert(os.ensureDirectory("build/errands"))
    local me, other = game.spawn(1, "Frank"), game.spawn(2, "Mira")
    me.state.look, other.state.look = Templates.codes[5], Templates.codes[2]
    local inbox = game.inbox.new()
    client.session = {players = {me, other}, id = 1, count = 2, inbox = inbox, action = function() end}
    window.resize(1280, 800)

    local function stand(player, x, z, yaw, gear)
        player.x, player.z, player.yaw, player.state.gear = x, z, yaw, gear
    end
    local function capture(name, yaw, hour)
        client.world.environment = game.environment.preview(hour or 14.5)
        client.world.belongings, client.camera.yaw = inbox.ground, yaw
        client.actors:update(client.session.players, 1)
        client:render(1, "build/errands/ort-" .. name .. ".png")
    end

    -- The light of the sky settles once the hour changes after the start.
    stand(me, 84, 13058, 0)
    capture("ausgang", 0.1, 23)
    stand(other, Board.x - 0.6, Board.z + 1.3, 0, {left = "parcel"})
    capture("ausgang", 0.1)
    stand(me, Board.x + 2.2, Board.z + 3.6, 0)
    capture("brett", -0.35)
    capture("nacht", -0.35, 23)
    stand(me, 84, 13044, 2.4, {left = "parcel", right = "parcel"})
    stand(other, 82.4, 13043, 2.8, {right = "parcel", back = "pack"})
    inbox.ground.eins = {id = "parcel", x = 85.2, z = 13043.2, yaw = 2.6, floor = 0}
    capture("zu-zweit", 2.9)
end
