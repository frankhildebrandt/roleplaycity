-- Six-metre bays. Origin is the centre of the reception threshold. Local +Z faces the street.
local defaultRooms = {"duene", "reede", "duene", "reede"}
local floor = 0.01

local function seating(objects)
    local function register(id, seats)
        local model = objects.library[id] or objects:define(id, {})
        model.seats = model.seats or seats
    end
    register("motel_sessel", {{z = 0.045}})
    register("motel_bank", {{x = -0.44, z = 0.055}, {x = 0.44, z = 0.055}})
end

local function planter(site, x, z)
    site:place("motel_kuebel", {x = x, z = z, lift = floor})
    site:place("motel_strandrose", {x = x, z = z, lift = floor + 0.455})
end

local function flowers(site, x, z, top)
    site:place("motel_krug", {x = x, z = z, lift = floor + top})
    site:place("motel_strauss", {x = x, z = z, lift = floor + top + 0.252})
end

local function sideTable(site, x, z)
    site:place("motel_beistelltisch", {x = x, z = z, lift = floor})
    flowers(site, x, z, 0.557)
end

local function nightstand(site, x, z, yaw)
    site:place("motel_nachttisch", {x = x, z = z, yaw = yaw, lift = floor})
    site:place("motel_tischlampe", {x = x, z = z, yaw = yaw, lift = floor + 0.57})
end

local function pillows(room, x, z, yaw)
    local spot = {x = x, z = z, yaw = yaw, lift = floor + 0.585}
    room:place("motel_kissen", spot)
    room:place("motel_zierkissen", spot)
end

local function duene(room)
    room:place("motel_doppelbett", {x = 1.17, z = -5.82, lift = floor})
    for _, x in ipairs({0.74, 1.6}) do pillows(room, x, -6.445) end
    for _, x in ipairs({-0.09, 2.43}) do nightstand(room, x, -6.55) end
    room:place("motel_kuestenbild", {x = 1.17, z = -6.991, lift = 1.943, scale = 0.92})
    room:place("motel_rettungsring", {x = 2.744, z = -3.32, lift = 1.83, yaw = -90})
    room:place("motel_teppich", {x = 1.17, z = -3.71, lift = floor})
    room:place("motel_sessel", {x = 2.024, z = -1.11, yaw = -133, lift = floor})
    sideTable(room, 0.91, -0.89)
end

local function reede(room)
    for _, z in ipairs({-3.38, -5.91}) do
        room:place("motel_einzelbett", {x = 1.67, z = z, yaw = -90, lift = floor})
        pillows(room, 2.295, z, -90)
    end
    nightstand(room, 2.45, -4.64, -90)
    room:place("motel_kuestenbild", {x = 2.819, z = -4.64, yaw = -90, lift = 2.023})
    room:place("motel_rettungsring", {x = 1.22, z = -6.912, lift = 1.78})
    room:place("motel_teppich", {x = -0.22, z = -3.339, yaw = 90, lift = floor})
    room:place("motel_sessel", {x = 0.28, z = -1.04, yaw = 141, lift = floor})
    sideTable(room, 1.355, -0.9)
end

local variants = {duene = duene, reede = reede}

local function bathroom(room)
    room:place("motel_badwand", {})
    room:place("motel_waschtisch", {x = -2.513, z = -5.052, yaw = 90, lift = 0.017})
    room:place("motel_spiegel", {x = -2.745, z = -5.052, yaw = 90, lift = 1.564})
    room:place("motel_wc", {x = -1.125, z = -6.595, lift = 0.017})
    room:place("motel_dusche", {x = -2.279, z = -6.443, lift = 0.017})
    room:place("motel_handtuchhalter", {x = -0.571, z = -5.294, yaw = -90, lift = 1.32})
    room:place("motel_wandleuchte", {x = -2.778, z = -5.052, yaw = 90, lift = 2.21})
end

local function furnish(room, index, variant)
    room:place(("motel_nummer_%02d"):format(index), {x = -0.603, z = 0.114, lift = 1.57})
    room:place("motel_wandleuchte", {x = -0.603, z = 0.094, lift = 2.06})
    room:place("motel_tuer", {x = -2.128, z = -0.044, yaw = 90, lift = floor})
    room:place("motel_fussmatte", {x = -1.53, z = 0.48, lift = floor})
    room:place("motel_vorhaenge", {x = 1.025, z = -0.222, lift = 0.393})
    room:place("motel_bank", {x = 0.94, z = 0.615, lift = floor})
    planter(room, 2.376, 0.559)
    room:place("motel_kofferablage", {x = -2.465, z = -2.545, yaw = 90, lift = floor})
    room:place("motel_koffer", {x = -2.465, z = -2.545, yaw = 90, lift = floor + 0.54})
    room:place("motel_pendelleuchte", {x = 0.15, z = -2.922, lift = 3.04})
    bathroom(room)
    variants[variant](room)
end

local function reception(site, rooms)
    site:place("motel_rezeption", {})
    site:place("motel_leuchtschild", {x = -5.85, z = 5.85, yaw = 10})
    site:place("motel_wappen", {z = 0.234, lift = 3.893})
    site:place("motel_rezeptionsschild", {z = 2.61, lift = 2.625})
    site:place("motel_fussmatte", {z = 0.48, scale = 1.33, lift = floor})
    for _, side in ipairs({-1, 1}) do
        planter(site, side * 2.192, 0.57)
        site:place("motel_wandleuchte", {x = side * 2.801, z = 0.169, lift = 2.135})
        site:place("motel_kuestenbild", {x = side * 2.819, z = -3.064, yaw = -90 * side, lift = 1.942})
        site:place("motel_sessel", {x = side * 2.038, z = -1.29, yaw = -134 * side, lift = floor})
        sideTable(site, side * 2.302, -2.465)
        site:place("motel_pendelleuchte", {x = side * 1.32, z = -4.339, lift = 3.04})
    end
    site:place("motel_pendelleuchte", {z = -1.472, lift = 3.04})
    site:place("motel_empfang", {z = -4.675, lift = floor})
    local board = {z = -6.974, lift = 1.688}
    site:place("motel_schluesselbrett", board)
    for i = 0, rooms - 1 do
        local row, column = math.floor(i / 3), i % 3
        site:place("motel_schluessel", {x = (column - 1) * 0.512, z = board.z + 0.122,
                                        lift = board.lift + 0.253 - row * 0.417})
    end
    site:place("motel_namenszug", {z = -6.981, lift = 2.548})
    site:place("motel_glocke", {x = 0.578, z = -4.454, lift = floor + 1.08})
    site:place("motel_gaestebuch", {x = -0.332, z = -4.487, yaw = -11, lift = floor + 1.08})
    flowers(site, -1.392, -4.755, 1.08)
    planter(site, -2.232, -6.384)
    site:place("motel_rettungsring", {x = 1.947, z = -6.912, lift = 1.95})
end

local function endWall(site, x, side)
    site:place("motel_wappen", {x = x + side * 0.059, z = -3.55, yaw = side * 90, lift = 1.965})
    site:place("motel_namenszug", {x = x + side * 0.053, z = -3.55, yaw = side * 90, lift = 0.824, scale = 1.17})
end

-- The renderer has eight light slots. Place them in the same transformed frame as the meshes.
local function lighting(items, first)
    local lamps = {}
    local function lamp(item, dy, forward, radius, color, power)
        lamps[#lamps + 1] = {
            x = item.x + item.s * forward, y = item.y + dy, z = item.z + item.c * forward,
            radius = radius, color = color, power = power,
        }
    end
    for i = first, #items do
        local item = items[i]
        local id = item.shape.id
        if id == "motel_leuchtschild" then
            for _, side in ipairs({-1, 1}) do lamp(item, 3.91, side * 1.35, 3.85, 0xffdc98, 0.82) end
        elseif id == "motel_pendelleuchte" then lamp(item, -0.769, 0, 5.15, 0xffdbac, 0.335)
        elseif id == "motel_wandleuchte" then lamp(item, -0.095, 0.395, 2.47, 0xffcf87, 0.438)
        elseif id == "motel_tischlampe" then lamp(item, 0.387, 0.248, 2.34, 0xffcc81, 0.462) end
    end
    return function(renderer, _, player)
        for _, light in ipairs(lamps) do
            light.distance = (light.x - player.x)^2 + (light.z - player.z)^2
        end
        table.sort(lamps, function(a, b) return a.distance < b.distance end)
        for i = 1, math.min(8, #lamps) do
            local light = lamps[i]
            if light.distance > 40^2 then break end
            renderer:light(light.x, light.y, light.z, light.radius, light.color, light.power)
        end
    end
end

return function(objects, origin, rooms)
    rooms = rooms or defaultRooms
    assert(#rooms >= 1 and #rooms <= 6, "Motel requires one to six rooms")
    for i = 1, #rooms do assert(variants[rooms[i]], "Unknown motel room variant") end
    seating(objects)
    local site = objects:group(origin)
    local first = #objects.all + 1
    reception(site, #rooms)
    endWall(site, -3, -1)
    endWall(site, #rooms * 6 + 3, 1)
    site:row("motel_aussengang", {count = #rooms + 1, dx = 6})
    site:row("motel_stuetze", {x = -3, z = 2.197, count = #rooms + 2, dx = 6})
    for index, variant in ipairs(rooms) do
        local bay = site:place("motel_zimmer", {x = index * 6})
        local room = objects:group({x = bay.x, z = bay.z, yaw = origin.yaw})
        furnish(room, index, variant)
    end
    return lighting(objects.all, first)
end
