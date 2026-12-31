package.path = "./?.lua;./?/init.lua;" .. package.path

local objects = require("games.linden").layout.objects
local loads = {baudi_haus_holzpaket = 22, baudi_haus_saecke = 15}
local decks, boards = {0.18, 1.68, 3.18}, 1.1155
local paved = 0.012
local racks, bundles = {}, {}
for _, item in ipairs(objects.all) do
    if item.shape.id == "baudi_haus_hochregal" then racks[#racks + 1] = item end
    if item.shape.id == "baudi_haus_holzpaket" then bundles[#bundles + 1] = item end
end

local function above(item, base)
    local dx, dz = item.x - base.x, item.z - base.z
    return dx*dx + dz*dz < 0.75^2 and item.y > base.y + 0.1
end

-- The highest shelf or board level that is not above the load by more than a millimetre.
local function support(item)
    local ground = objects.height(item.x, item.z)
    local best = item.y < ground + paved/2 and ground or ground + paved
    for _, rack in ipairs(racks) do
        for _, deck in ipairs(decks) do
            local top = rack.y + deck
            if above(item, rack) and top < item.y + 0.001 then best = math.max(best, top) end
        end
    end
    for _, base in ipairs(bundles) do
        local top = base.y + boards*base.scale
        if above(item, base) and top < item.y + 0.001 and math.abs(item.x-base.x) + math.abs(item.z-base.z) < 0.001 then
            best = math.max(best, top)
        end
    end
    return best
end

-- Shelves keep 0.1 mm for the overlap check of the workshop. Everything else touches.
local worst = 0
for _, item in ipairs(objects.all) do
    local id = item.shape.id
    if loads[id] then
        local gap = item.y - support(item)
        worst = math.max(worst, math.abs(gap))
        assert(gap > -0.000001 and gap < 0.000101, ("%s at %.3f, %.3f floats by %.4f mm"):format(id, item.x, item.z, gap*1000))
        loads[id] = loads[id] - 1
    end
end
assert(loads.baudi_haus_holzpaket == 0 and loads.baudi_haus_saecke == 0, "Another load was placed or removed")
print(("PASS Baudi cargo | 37 loads in contact, largest gap %.6f mm"):format(worst*1000))
