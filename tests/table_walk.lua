local function steer(delta)
    if math.abs(delta) < 0.065 then return 0 end
    return math.max(-1, math.min(1, delta * 4))
end

-- Enter through the open door and approach opposite chairs without crossing the table.
return function(pair, me, other, session)
    if me.state.sitting then
        if other.state.sitting then
            assert(me.yaw * other.yaw < 0 and math.abs(me.z - other.z) < 0.01)
            pair:stage("together")
        end
        return 0, 0
    end
    if pair.sitRequested then return 0, 0 end
    if me.z > 0.5 then
        local x = steer(-me.x)
        return x, x == 0 and -1 or 0
    end
    local z = steer((pair.slot == 1 and -2.25 or -1.32) - me.z)
    if z ~= 0 then return 0, z end
    local x = steer((pair.slot == 1 and -2.08 or -4.61) - me.x)
    if x ~= 0 then return x, 0 end
    assert(pair.client.game.interaction(pair.client.world, me, session.players) == "sit")
    session:action("use")
    pair.sitRequested = true
    return 0, 0
end
