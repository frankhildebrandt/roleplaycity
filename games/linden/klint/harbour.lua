local Deck = require("games.linden.klint.expressway.deck")
local Paths = require("games.linden.island.paths")
local Harbour = {coasts = {}, lanes = {}, links = {}}

-- Keep the freight berths straight. Beyond the quays the older roads follow the headlands.
local function coast(points, smooth)
    Harbour.coasts[#Harbour.coasts+1] = Paths.curve(points,true,smooth or 0)
end

coast({
    198,11578, 244,11539, 314,11504, 360,11520, 470,11520, 526,11534,
    622,11516, 681,11539, 742,11530, 783,11578, 768,11621, 724,11661,
    710,11728, 716,11781, 714,11856, 714,11916, 726,12001, 707,12080,
    707,12217, 712,12282, 662,12291, 621,12312, 610,12372, 530,12389,
    515,12469, 474,12485, 413,12479, 372,12496, 296,12474, 289,12406,
    237,12384, 199,12370, 185,12312, 109,12285, 101,12209, 100,12158,
    91,12070, 105,11994, 98,11918, 102,11849, 102,11755, 96,11670,
    55,11624, 48,11562, 96,11508, 141,11503, 176,11533,
})
coast({
    -270,11671, -222,11637, -130,11655, -78,11672, -51,11712, -54,11830,
    -46,11903, -62,11990, -43,12069, -52,12144, -53,12222, -112,12252,
    -141,12313, -214,12354, -288,12342, -329,12310, -400,12313, -442,12243,
    -421,12199, -375,12172, -375,11902, -366,11863, -319,11830, -326,11775,
    -302,11722,
})
coast({
    890,11746, 938,11722, 1040,11740, 1136,11712, 1196,11734, 1237,11791,
    1224,11862, 1253,11918, 1241,11969, 1205,12017, 1193,12093, 1236,12141,
    1223,12211, 1172,12236, 1127,12325, 1158,12375, 1101,12435, 1018,12458,
    967,12432, 932,12369, 874,12328, 868,12255, 864,12162, 875,12091,
    862,12033, 869,11918, 870,11802,
})
coast({
    -403,12655, -365,12562, -252,12501, -130,12531, -57,12502,
    11,12562, 163,12572, 212,12656, 164,12748, 239,12839, 192,12951,
    177,12989, 190,13024, 242,13024, 254,13033, 254,13055, 254,13300,
    254,13333, 244,13344, 217,13344, -356,13344, -383,13344, -394,13332,
    -394,13306, -394,13053, -394,13038, -379,13024, -344,13024, -208,13024,
    -183,13014, -191,12915, -257,12835,
    -405,12856, -466,12756,
},2)
coast({
    537,12706, 665,12560, 766,12578, 890,12503, 964,12540, 949,12608,
    1013,12677, 1146,12641, 1254,12718, 1290,12772, 1264,12846, 1196,12892,
    1112,12886, 1056,12930, 1028,12990, 986,13036, 940,13042, 910,13029,
    882,13023, 854,13027, 820,13034, 786,13012, 744,12972, 690,13004,
    630,12994, 578,12960, 551,12916, 606,12807,
},2)

-- The cliff edge behind the beach of The Breakers. Lots and gardens keep their distance to this older shoreline.
Harbour.bluff = Paths.curve({
    537,12706, 665,12560, 766,12578, 890,12503, 964,12540, 949,12608,
    1013,12677, 1146,12641, 1260,12754, 1184,12863, 1076,12834, 997,12929,
    950,13022, 852,13038, 743,12918, 679,12969, 554,12918, 606,12807,
},true,2)

local function link(name, ax, az, bx, bz)
    Harbour.links[#Harbour.links+1] = {name=name, a={x=ax,z=az}, b={x=bx,z=bz}}
end
link("Foundry Crossing",312,12456,120,12648)
link("Narrows Bridge",504,12456,696,12648)


-- Join the parent road before subdivision so the approach follows the junction tangent.
local function junction(x,z)
    local best, point = 20^2
    for _, lane in ipairs(Harbour.lanes) do
        for _, p in ipairs(lane.points) do
            local d = (p.x-x)^2+(p.z-z)^2
            if d < best then best, point = d, p end
        end
    end
    return point
end

local function street(name, style, shops, points)
    for _, i in ipairs({1,#points-1}) do
        local p = junction(points[i],points[i+1])
        if p then points[i],points[i+1] = p.x,p.z end
    end
    local road = {name=name, style=style, shops=shops, points=Paths.curve(points,false)}
    Harbour.lanes[#Harbour.lanes+1] = road
end
street("Shipwright Street","quay",true,{
    216,11592, 176,11612, 128,11602, 98,11566, 129,11542, 176,11573, 216,11592,
})
street("Exchange Slip","loft",false,{
    600,11592, 677,11589, 728,11577, 716,11603, 656,11662, 648,11688,
})
street("Old Furnace Road","quay",false,{
    -360,12168, -401,12233, -355,12279, -259,12291, -219,12318, -141,12268, -109,12201, -72,12168,
})
street("Kiln Road","tenement",true,{
    -109,12201, -215,12206, -300,12228, -401,12233,
})
street("Shale Cut","quay",false,{
    -168,12168, -174,12203, -205,12262, -219,12318,
})
street("Rivet Street","estate",true,{
    1080,11784, 1141,11770, 1180,11810, 1169,11855, 1194,11917, 1167,11966, 1080,11976,
})
street("Dyers Walk","loft",false,{
    1080,12072, 1136,12082, 1170,12166, 1138,12235, 1080,12264,
})
street("Basin Road","loft",false,{
    888,12264, 975,12306, 1002,12376, 1077,12388, 1100,12330, 1080,12264,
})
street("Derrick Street","tenement",false,{
    -254,12548, -239,12630, -199,12676, -201,12736, -228,12803,
})
street("Anchor Street","quay",true,{
    -239,12630, -287,12672, -266,12745, -191,12736, -131,12710, -67,12750, 37,12767, 144,12840,
})
street("Whaler Road","quay",false,{
    -254,12548, -166,12585, -85,12602, -62,12550, 49,12606, 46,12651,
})
street("Cooper Street","quay",false,{
    -85,12602, -15,12614, 46,12651,
})
street("Forge Street","quay",false,{
    46,12651, 120,12648,
})
street("Ropewalk","tenement",false,{
    -254,12548, -300,12572, -345,12612, -346,12690,
})
street("South Mill Road","loft",true,{
    -123,12719, -103,12797, -141,12866, -90,12960, -9,12906, 78,12936, 144,12840,
})
street("Dry Dock Lane","quay",false,{
    120,12648, 88,12698, 37,12767, -9,12906,
})
street("Belmont Drive","residential",false,{
    696,12648, 762,12640, 835,12598, 892,12628, 901,12712, 833,12763,
    767,12716, 665,12707, 631,12763, 662,12840,
})
street("Breaker Street","residential",false,{
    662,12840, 724,12829, 791,12858, 924,12827, 988,12768, 1095,12740, 1157,12777,
})
street("Tideway","residential",false,{
    901,12712, 936,12763, 988,12768,
})
street("South Reach","residential",false,{
    833,12763, 811,12821, 791,12858, 859,12956, 918,12925, 924,12827,
})

street("Hawser Quay","quay",false,{
    -346,12690, -397,12698, -410,12755, -364,12814, -291,12816, -228,12803,
})
street("Smelter Lane","tenement",false,{
    -85,12602, -103,12657, -123,12719,
})
street("North Basin","quay",false,{
    120,12648, 160,12655, 146,12699, 88,12698,
})
street("Beacon Point","residential",false,{
    835,12598, 879,12565, 918,12584, 919,12637, 892,12628,
})
street("Net Loft Road","residential",false,{
    1095,12740, 1112,12700, 1158,12704, 1195,12757, 1157,12777,
})

street("Canal Avenue","estate",true,{
    -346,12690, -259,12678, -199,12676, -103,12657, -30,12665, 88,12698,
})
street("Chandler Street","loft",false,{
    -15,12614, -30,12665, -38,12703, -67,12750, -60,12940,
})
street("Iron Avenue","estate",false,{
    -228,12803, -103,12797, -38,12816, 97,12869, 119,12876,
})
street("Foundry Row","tenement",false,{
    -131,12859, -97,12857, -24,12868, 8,12854,
})
street("Ballast Street","quay",false,{
    -129,12879, -162,12962, -75,12997, 9,12960, 65,12971, 154,12933, 144,12840,
})
local points = require("games.linden.klint.lanes.points")
points.connect(Harbour.lanes)
local salt = Paths.curve({87,12755, 134,12755, 146,12699},false)
salt[#salt] = assert(junction(146,12699))
table.insert(salt,1,points)
Harbour.lanes[#Harbour.lanes+1] = {name="Salt Street",style="loft",points=salt}
street("Cutler Street","estate",false,{
    1080,11880, 1169,11855,
})
street("Shuttle Row","loft",false,{
    1167,11966, 1136,12082,
})
street("Paper Mill Road","loft",false,{
    1080,12168, 1170,12166,
})
street("Pier Road","quay",false,{
    216,11592, 281,11558, 373,11555, 408,11555, 481,11558, 540,11572, 600,11592,
})

-- Carry Dry Dock Lane across South Mill and separate the two terminal junctions.
street("Dock Cut","quay",false,{2,12915, 3,12964})
street("Approach Road","quay",false,{
    57,12966, 62,13006, 56,13025, 56,13041, 84,13042, 114,13041, 114,13018, 98,12957,
})

Harbour.links[3] = {name="South Channel Bridge",a=assert(junction(-219,12318)),b=assert(junction(-254,12548))}

-- The foot of the expressway is fixed, only the far end follows Whaler Road.
Harbour.lanes[#Harbour.lanes+1] = {
    name="Belt Approach",style="quay",shops=false,points={{x=24,z=12576,flare=Deck.edge-0.5},assert(junction(29,12599))},
}

return Harbour
