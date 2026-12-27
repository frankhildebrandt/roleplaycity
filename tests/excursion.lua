local Atlas = require("games.linden.island.atlas")
local pass = Atlas.targets.pass

-- Clients may depart on different ticks. Keep the trip running while the other actor is out of range.
return function(pair, me, other, elapsed, received)
    local client = pair.client
    if pair.state == "standing" then
        if not me.state.sitting and (not other or not other.state.sitting) and elapsed > 0.6 then
            client:action("map")
            for index, stop in ipairs(Atlas.stops) do
                if stop == pass then client.hud.map.index = index end
            end
            pair:stage("island-map")
        end
    elseif pair.state == "island-map" and elapsed > 0.5 then
        client.hud:dismiss()
        client:action("travel:" .. pass.id)
        pair:stage("travel")
    elseif pair.state == "travel" and me.z < pass.z + 3 and other then
        assert(math.abs(other.z - pass.z) < 3 and client.world:height(me.x, me.z) > 60)
        pair:stage("pass")
    elseif pair.state == "pass" then
        if me.z > pass.z - 10 then return 0, -1 end
        if other and other.z <= pass.z - 10 and received >= 20 then
            assert(client.scene.avatars[other.id].motion.ground > 60)
            pair.onPass = true
            pair:stage("summit")
        end
    elseif pair.state == "summit" and elapsed > 0.75 then
        client:action("travel:see")
        pair:stage("lake")
    elseif pair.state == "lake" and math.abs(me.z - Atlas.targets.see.z) < 3 and other then
        pair:stage("lakeside")
    elseif pair.state == "lakeside" then
        if me.x < 1302.5 + (pair.slot - 1) * 0.85 then return 1, 0 end
        if me.z > -2399 then return 0, -1 end
        pair:stage("entrance")
    elseif pair.state == "entrance" then
        if me.z > -2412.5 then return 0, -1 end
        if other and other.z < -2411 then pair:stage("inside") end
    elseif pair.state == "inside" and elapsed > 0.65 and received > 14 then
        pair:stage("exchange")
    end
    return 0, 0
end
