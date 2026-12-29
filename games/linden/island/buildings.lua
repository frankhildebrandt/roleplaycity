-- One placement list feeds the skyline, the near meshes and the server's footprints.
local plans = {}
local sizes = {
    lighthouse = {10,10,36}, lookout = {8,8,18}, mill = {14,14,24}, barn = {22,14,10},
    chalet = {14,11,9}, house = {13,11,9}, block = {20,17,18}, hall = {24,18,16},
    clock = {12,12,36}, depot = {26,18,11}, crane = {10,10,24}, terminal = {26,14,9},
}

local lot = 0
local function add(kind, x, z, facing, height)
    local seed = lot * 379 + 143
    lot = lot + 1
    if not x then return end
    local size = sizes[kind]
    plans[#plans + 1] = {
        x = x, z = z, kind = kind, w = size[1], d = size[2], h = height or size[3],
        seed = seed, facing = facing or 1,
    }
end

local function row(kind, z, facing, xs, heights)
    for i, x in ipairs(xs) do add(kind, x, z, facing, heights and heights[i]) end
end

-- Old town, market and canal. Short sight lines give way to the taller western blocks.
add("clock", -18, -95)
add("hall", 6, -91)
row("block", -153, 1, {-162,-134,-76,-13,15,62,86,147,178}, {23,32,28,21,23,19,21,22,18})
row("block", -88, 1, {-168,-143,-76,62,85,134,158}, {32,25,24,21,25,18,22})
row("block", -62, -1, {-158,-77,74,175}, {29,18,21,19})
row("block", -13, 1, {-160,-135,146,171}, {22,18,20,24})
row("house", -8, 1, {-89,126,191})
-- Zweitfaden occupies the former block at -54. Reserve its seed for the rest of the island.
row("block", 43, -1, {-166,-142,-79,false,67,92,139,166}, {32,26,19,20,21,22,20,18})
row("house", 82, 1, {-154,-132,-73,-30,-7,14,64,87,135,156,182})
row("block", 106, -1, {-167,-136,-80,-16,11,72,177}, {28,22,24,18,21,19,23})
row("house", 155, 1, {-169,-130,-77,-22,14,53,78,132,161})
row("house", 186, -1, {-146,-71,-14,65,87,153,181})

add("lighthouse", -941, -6582)
add("house", -984, -6604)
add("house", -986, -6533, -1)
add("chalet", -894, -4052)
add("chalet", -894, -4012, -1)
add("lookout", -2041, -3388, -1)
row("chalet", -2711, 1, {-2872,-2847,-2823})
row("chalet", -2656, -1, {-2875,-2841})
add("barn", -2857, -2614, -1)
add("chalet", 1274, -2413)
add("mill", 707, -1559)
row("house", -1577, 1, {730,750})
add("barn", 636, -1503, -1)
add("barn", 629, -1582)
add("house", 707, -1504, -1)
add("barn", 839, 1572)
add("house", 815, 1570)
add("house", 847, 1631, -1)
add("barn", 909, 1557)
add("house", -1270, 1575)
add("barn", -1250, 1624, -1)

-- Waterfronts. Keep both ferry approaches free of buildings.
add("terminal", -3588, -724)
row("house", -732, 1, {-3556,-3537,-3516})
row("house", -664, -1, {-3586,-3565,-3545,-3518})
add("depot", -3468, -734)
row("house", -2124, 1, {3173,3191,3217,3238})
row("house", -2055, -1, {3174,3200})
add("terminal", 453, 3590, -1)
add("crane", 395, 3591)
add("crane", 332, 3574)
row("depot", 3514, -1, {322,390,458,534})
row("depot", 3415, 1, {333,389,457})
row("house", 3370, 1, {381,399,454,471})
for _, plot in ipairs(require("games.linden.island.neighbours")) do
    plans[#plans + 1] = plot
end
for _, plot in ipairs(require("games.linden.island.rows")) do
    plans[#plans + 1] = plot
end
return plans
