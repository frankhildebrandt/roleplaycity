-- The landing at Mist Wharf between two warehouses. The quay runs along X, the town lies towards +Z.
local Site = {
    x = 408, road = 11530, quay = 11520.8, front = 11525, back = 11550.5, rail = 11520.5, sea = 11520,
    cap = 0.055, high = 0.16,
}
local low = 0.06

-- The forecourt falls gently from the pavement to the coping, so the rain runs off into the harbour.
function Site.level(z)
    return low + (Site.high - low) * math.min(1, math.max(0, (z - Site.front) / (Site.road - Site.front)))
end

-- The two gables stand slightly askew. The paving reaches a hand deep below both of them.
function Site.west(z) return 386.81 + (z - 11535.2) * 0.0142 end
function Site.east(z) return 429.35 - (z - 11535.7) * 0.0378 end

return Site
