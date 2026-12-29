local houses = require("games.linden.island.neighbours")
local Frame = require("games.linden.scenery.buildings.coastline.frame")
local Store = require("games.linden.scenery.buildings.coastline.store")
local stalls = {
    Apfelkiste = "marktstand", ["Blütenreich"] = "blumenstand", Frischemarkt = "marktstand",
    Rosenrot = "blumenstand", Hafenbrot = "marktstand", ["Inselkräuter"] = "blumenstand",
    Hofladen = "marktstand", Strandperle = "blumenstand", Kornkammer = "marktstand",
}
local maps = {Stadtbote = true, Posthorn = true, Hafenkiosk = true, Badehaus = true, Zollhaus = true}
local quays = {Westhafen = true, ["Werftstraße"] = true}

local function place(group, model, x, z, yaw)
    local object = group:place("inselgut_" .. model, {x = x, z = z, yaw = yaw})
    object.fixed = true
end

-- Keep the door and the passage to the next yard open. Park the wheels in the rack slots.
local function bikes(group, x, seed)
    place(group, "radstaender", x, 5.34)
    for i = -1, 1 do
        if (seed + i) % 4 ~= 0 then
            local model = (seed + i) % 3 == 0 and "rad_rot" or "rad_mint"
            place(group, model, x + 0.78 * i, 6.2, 90)
        end
    end
end

local function shop(group, house)
    local seed, name = house.seed, house.name
    local entry = Store.entrance(house, Frame.size(house))
    local x = (entry < 0 or entry == 0 and seed % 2 == 0) and 3.1 or -3.1
    if stalls[name] then
        place(group, stalls[name], x, 6.25)
    elseif maps[name] then
        place(group, "ortsplan", x, 5.75)
    elseif quays[house.street] and seed % 3 ~= 0 then
        place(group, "reusen", x - 0.58, 5.76, 8)
        place(group, "taukiste", x + 0.77, 5.55, -12)
    elseif seed % 5 < 2 or name == "Rad & Speiche" then
        bikes(group, x, seed)
    elseif seed % 5 == 2 then
        place(group, "bank", x, 5.77)
    elseif not house.joinLeft or not house.joinRight then
        local side = house.joinLeft and 1 or -1
        place(group, "wegweiser", side * 3.7, 6.52)
        x = side * 3.1
    end
    local other = x > 0 and -3.5 or 3.5
    if seed % 7 == 0 then
        place(group, "briefkasten", other, 5.63)
    elseif seed % 4 == 1 then
        place(group, "bank_weiss", other, 5.75)
    end
end

local function garden(group, house)
    local seed = house.seed
    local x = (seed % 8 < 4 and 1 or -1) * (3.3 + seed % 3 * 0.31)
    place(group, seed % 5 < 2 and "rosen_rot" or "rosen_rosa", x, 5.92)
    if seed % 3 ~= 0 then place(group, "zaun", x, 6.49) end
    if seed % 4 == 0 then
        place(group, "bank_weiss", -x, 5.92)
    elseif seed % 4 == 1 then
        place(group, "zaun", -x, 6.49)
        place(group, "briefkasten", -x * 0.53, 6.35)
    elseif seed % 4 == 2 then
        place(group, "rad_rot", -x, 5.53, 5)
    end
end

return function(objects)
    for _, house in ipairs(houses) do
        local yaw = house.yaw + (house.facing < 0 and 180 or 0)
        local group = objects:group({x = house.x, z = house.z, yaw = yaw})
        if house.name then shop(group, house) else garden(group, house) end
    end
end
