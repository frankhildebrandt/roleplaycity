local Ground = {}

-- Aprons and drives meet the existing road mesh. The freight siding ends west of the scrapyard.
local yards = {
    {438,3164, 482,3204}, {414,3178, 440,3190}, {418,3194, 440,3202},
    {518,3590, 550,3636}, {528,3568, 540,3592},
    {148,2706, 184,2752}, {182,2714, 208,2726}, {182,2736, 212,2748},
    {582,3484, 606,3508}, {574,3488, 584,3500},
    {96,3324, 124,3356}, {80,3344, 140,3352}, {104,3302, 116,3326},
}

function Ground.pave(pave)
    for _, lot in ipairs(yards) do pave(unpack(lot)) end
end

-- Use the two-metre terrain grid for the dock ramp, plunge pool and raised wagon floor.
function Ground.grade(platform, height)
    platform(460,3184, 44,40, height(442,3184), 16)
    platform(534,3614, 32,48, 0, 9)
    platform(166,2729, 36,46, height(178,2720), 16)
    platform(594,3496, 24,24, 0, 6)
    local rail = height(110,3328)
    platform(110,3340, 60,32, rail, 14)

    platform(534,3618, 12,28, -1.5, 2)
    platform(534,3602, 12,0, 0, 6)
    platform(596,3502, 4,0, -0.84, 2)
    platform(106,3348, 8,4, rail+0.82, 2)
end

return Ground
