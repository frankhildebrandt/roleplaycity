local Water = require("games.linden.island.water")
local Breath = {warning = 0.25, reserve = 36, cylinder = 240}
local min, max = math.min, math.max

-- A surfaced diver breathes freely. A hired cylinder can only be exchanged on shore.
function Breath.recover(state, dt)
    if not state.air then return end
    state.air = min(1, state.air + dt/9)
    if not state.depth and state.air >= 1 then state.air = nil end
end

-- Spend bottle air before breath. Keep the fractional last tick when a cylinder runs out.
function Breath.step(player, dt)
    local state = player.state
    if player.admin and player.admin.immortal then
        player.blackout, state.air = nil, 1
        return
    end
    if state.depth == 0 then
        player.blackout = nil
        return Breath.recover(state, dt)
    end
    local work = 1 + player.speed*0.14 + (state.stroke and 0.12 or 0)
    local demand = dt * work * (1 + state.depth*0.045)
    if state.tank and state.tank > 0 then
        local left = state.tank*Breath.cylinder - demand
        state.tank = max(0, left/Breath.cylinder)
        demand = max(0, -left)
    end
    state.air = max(0, state.air - demand/Breath.reserve)
    if state.air == 0 then
        player.blackout = (player.blackout or 0) + dt
        return player.blackout >= 3.5
    end
end

local function mouth(p)
    return {x = p.x, y = Water.surface(p.x, p.z) - p.state.depth, z = p.z}
end

-- An alternate regulator reaches one nearby diver, never through rock or across floors.
function Breath.partner(world, player, players)
    local state = player.state
    if (state.tank or 0) < 0.1 or not state.depth then return end
    local distance, partner = 2.25^2
    for _, other in pairs(players) do
        local q = other.state
        if other.id ~= player.id and (q.floor or 0) == (state.floor or 0)
            and q.depth and q.depth > 0 and (q.air or 1) <= Breath.warning then
            local d2 = (player.x-other.x)^2 + (player.z-other.z)^2 + (state.depth-q.depth)^2
            if d2 < distance and world:trace(mouth(player), mouth(other)) == 1 then
                distance, partner = d2, other
            end
        end
    end
    return partner
end

function Breath.share(player, partner)
    player.state.tank = player.state.tank - 0.1
    partner.state.air, partner.blackout = 0.75, nil
    return true
end

return Breath
