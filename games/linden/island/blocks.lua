local Atlas = require("games.linden.island.atlas")
local Lanes = require("games.linden.island.lanes")
local buildings = require("games.linden.island.buildings")
local pads = require("engine.world.buckets").new(24)
local abs, min, max = math.abs, math.min, math.max

local function pave(x1, z1, x2, z2, surface)
    pads:add({x1, z1, x2, z2, surface or "town"}, x1, z1, x2, z2)
end

for _, site in pairs(require("games.linden.places.stories.sites")) do
    if site.surface then
        pave(site.x-site.rx, site.z-site.rz, site.x+site.rx, site.z+site.rz, site.surface)
    end
end

-- Pedestrians enter the yard on the south side of the weighbridge road.
pave(270, 3431, 280, 3441)

-- Market, quay promenade and smaller courts connected to the street.
pave(-46, -100, 25, -46)
pave(-74, -25, 74, 26)
pave(-18, 77, 31, 95)
pave(-180, 162, -119, 181)
pave(128, -79, 184, -69)

-- Street cafés in the three wider bends of the south quay.
pave(-160, 201, -138, 208)
pave(-91, 201, -68, 207)
pave(146, 201, 171, 208)

-- The aprons stop at the edge of each working yard. The gardens behind them stay green.
pave(429, 3564, 481, 3582)
pave(424, 3558, 429, 3585)
pave(429, 3579, 435, 3596)
pave(364, 3553, 407, 3563)
pave(444, 3428, 482, 3447)
pave(-3620, -716, -3575, -689)
pave(-3590, -698, -3568, -677)
pave(-3564, -713, -3514, -703)
pave(-3544, -724, -3532, -704)
pave(-3589, -679, -3513, -671)
require("games.linden.places.fishery.shore").pave(pave)
pave(393, 3472, 399, 3497)
pave(316, 3563, 349, 3584)
pave(381, 3574, 407, 3598)
pave(411, 3581, 466, 3598)
require("games.linden.places.docks.ground").pave(pave)

-- Small gathering places at the mill, marsh, sawmill and beach.
pave(636, -1548, 669, -1543)
pave(724, -1525, 755, -1521)
pave(808, 1537, 838, 1542)
pave(874, 1615, 878, 1639)
pave(-2908, -2689, -2904, -2651)
pave(3179, -2034, 3222, -2028)

-- Keep a short paved walk from every arrival to its threshold, including offset doors.
require("games.linden.places.cape.plan").pave(pave)
require("games.linden.places.asphalt.plan").pave(pave)
for _, v in ipairs(Atlas.venues) do
    local x, z = v.origin.x, v.origin.z
    pave(min(x, v.x)-2, min(z, v.z)-2, max(x, v.x)+2, max(z, v.z)+2)
end

local function district(x, z)
    return (abs(x) < 225 and abs(z) < 225) or (abs(x - 434) < 160 and abs(z - 3466) < 138)
        or (abs(x + 3560) < 82 and abs(z + 700) < 90)
end

-- Continuous footways along the front of a row, with the wider aprons reserved for freight.
for _, b in ipairs(buildings) do
    if b.kind == "terrace" or district(b.x, b.z) then
        local dx = b.yaw == 90 and b.facing or 0
        local dz = b.yaw ~= 90 and b.facing or 0
        local width = (b.kind == "depot" or b.style == "warehouse") and 8 or b.name and 3.6 or 2.4
        local x, z = b.x + dx*b.w/2, b.z + dz*b.d/2
        -- Start one terrain cell behind the wall so interpolation cannot grow grass under a door.
        local w, d = abs(dz)*b.w/2 + 1, abs(dx)*b.d/2 + 1
        local u, v = x - dx*3, z - dz*3
        local a, c = x + dx*width, z + dz*width
        pave(min(u,a)-w, min(v,c)-d, max(u,a)+w, max(v,c)+d)
    end
end

-- Courtyards replace the old wall-to-wall paving, without spawning wild trees in the city.
return function(x, z)
    local list = pads:at(x, z)
    if list then
        for i = 1, #list do
            local p = list[i]
            if x >= p[1] and x <= p[3] and z >= p[2] and z <= p[4] then return p[5] end
        end
    end
    if district(x, z) then return Lanes.nearest(x, z) < 2.3 and "town" or "garden" end
    if Lanes.bend(x, z) < 1.65 then return "town" end
end
