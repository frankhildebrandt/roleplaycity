-- Heel setback and raised toe length follow the outsole, not the height of the boot shaft.
-- Measurements are in millimetres on the two unscaled rigs, relative to the ankle and ball joints.
local flat, block, pin = {67.53, 51.72}, {57.83, 43.41}, {30.79, 20.27}

-- Turned heels share the pin's axis and extend past its 6 mm tip by the scaled difference in radius.
local function raised(radius)
    return {pin[1] + 1.04 * (radius - 6), pin[2] + 0.89 * (radius - 6)}
end

local heels = {
    [9] = block, [10] = block, [11] = block, [13] = block, [15] = block, [16] = block, [17] = block,
    [18] = block, [19] = pin, [25] = block, [27] = pin, [28] = block, [29] = pin, [31] = block,
    [32] = block, [33] = block, [34] = block, [40] = block, [41] = block,
    [42] = raised(12), [43] = raised(9), [44] = raised(15), [45] = raised(19), [46] = block, [47] = raised(18),
}

-- Sole lengths beyond the standard 270 mm last in scripts/characters/footwear/shoe.py.
local extra = {
    [2] = 5, [4] = 4, [6] = 4, [7] = -3, [9] = 7, [10] = 18, [11] = 9, [15] = 10, [16] = 31,
    [17] = 9, [19] = 23, [25] = 4, [26] = 5, [27] = 14, [28] = 6, [29] = 30,
    [32] = 5, [33] = 20, [34] = 6, [35] = -3, [36] = -4, [37] = 7, [38] = 9, [39] = 3, [40] = 7,
    [41] = 26, [42] = 11, [43] = 26, [45] = 23, [46] = 6,
}

-- The bevel of the tread shortens the tip slightly before scaling it to each rig.
return function(body, cut)
    if not cut or cut == 1 then return end
    local offset = (extra[cut] or 0) * 0.9802
    local tip = body == 1 and 77.24 + offset * 1.04 or 69.36 + offset * 0.89
    local spring = body == 1 and 7 or 6.32
    return {heel = (heels[cut] or flat)[body] * 0.001, tip = tip * 0.001, spring = spring * 0.001}
end
