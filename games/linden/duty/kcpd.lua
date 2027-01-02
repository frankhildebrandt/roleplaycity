local Ranks = require("games.linden.duty.ranks")
local KCPD = {
    vests = {"Warnweste", "Kugelschutzweste", "Kugelschutzweste mit Warnbezug"},
}

-- The numbers of the police uniforms.
function KCPD.uniformed(duty)
    return duty ~= nil and duty >= 1 and duty <= 5
end

-- A studio preview stands at the origin. Resolve the island on the actual player first.
function KCPD.kit(player)
    local state = player.state
    if KCPD.uniformed(state.duty) and player.z > 10000 then return state.vest or 0 end
end

-- Keep the existing rank in the low four bits of the shared six-bit duty field. Everybody around receives it, so a shift in
-- plain clothes stays out. Only its owner hears about that, see Jobs:tell.
function KCPD.pack(state)
    return (Ranks.uniform(state.duty) or 0) + 16 * (state.vest or 0)
end

function KCPD.read(state, code)
    local rank, vest = code % 16, math.floor(code / 16)
    if rank > 15 or vest > 0 and not (KCPD.uniformed(rank) and KCPD.vests[vest]) then return false end
    if rank > 0 then state.duty = rank end
    if vest > 0 then state.vest = vest end
    return true
end

return KCPD
