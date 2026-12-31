local KCPD = {
    ranks = {"Cadet", "Officer", "Sergeant", "Deputy Chief", "Chief of Police"},
    vests = {"Warnweste", "Kugelschutzweste", "Kugelschutzweste mit Warnbezug"},
}

-- A studio preview stands at the origin. Resolve the island on the actual player first.
function KCPD.kit(player)
    local state = player.state
    if KCPD.ranks[state.duty] and player.z > 10000 then return state.vest or 0 end
end

-- Keep the existing rank in the low four bits of the shared six-bit duty field.
function KCPD.pack(state)
    return (state.duty or 0) + 16 * (state.vest or 0)
end

function KCPD.read(state, code)
    local rank, vest = code % 16, math.floor(code / 16)
    if rank > 15 or vest > 0 and not (KCPD.ranks[rank] and KCPD.vests[vest]) then return false end
    if rank > 0 then state.duty = rank end
    if vest > 0 then state.vest = vest end
    return true
end

return KCPD
