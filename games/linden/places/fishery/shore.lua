local Shore = {}

-- Join the two harbour loops without crossing the market stalls or the ferry landing.
function Shore.trails(add)
    add("trail", "Wachweg", {
        -3566,-762, -3566,-775, -3588,-785, -3605,-808, -3626,-820, -3636,-820, -3641,-820,
    })
    add("trail", "Batteriepfad", {
        -3635,-820, -3635,-847, -3656,-890, -3642,-927, -3663,-980, -3670,-1024, -3670,-1055,
    })
    add("trail", "Wrackgang", {
        -3552,-636, -3552,-606, -3570,-577, -3569,-545, -3530,-496, -3520,-464, -3520,-443,
    })
end

function Shore.markers(objects)
    objects:place("fishery_wachweg", {x = -3569.6, z = -765.34, yaw = 26}).fixed = true
    objects:place("fishery_batteriepfad", {x = -3638.67, z = -824.25, yaw = 56}).fixed = true
    objects:place("fishery_wrackgang", {x = -3555.88, z = -630.85, yaw = 152}).fixed = true
end

-- The two raked banks and the slip follow the same two-metre grid as feet and cameras.
function Shore.grade(platform, natural)
    platform(-3629, -724, 24, 22, 0, 4)
    for side = -1, 1, 2 do
        platform(-3629 + side * 6, -723, 6, 6, .42, 2, side * .14)
    end
    platform(-3652, -820, 24, 24, 0, 10)
    platform(-3677, -820, 26, 8, -1.625, 2, .125)
    platform(-3192, -692, 24, 22, natural(-3192, -696), 10)
    platform(-3670, -1074, 32, 24, natural(-3670, -1074), 16)
    platform(-3520, -426, 20, 16, natural(-3520, -426), 9)
end

-- Extend paving under the first row of floor tiles, leaving the strand around the wrecks intact.
function Shore.pave(pave)
    pave(-3640, -734, -3618, -708)
    pave(-3632, -708, -3626, -685)
    pave(-3632, -689, -3608, -685)
    pave(-3665, -831, -3640, -809)
    pave(-3687, -824, -3664, -816)
    pave(-3203, -703, -3181, -682)
    pave(-3195, -718, -3189, -703)
    pave(-3684, -1085, -3656, -1065)
    pave(-3673, -1065, -3667, -1054)
    pave(-3523, -444, -3517, -424)
end

return Shore
