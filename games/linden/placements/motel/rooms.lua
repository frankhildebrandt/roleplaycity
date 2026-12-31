-- Six-metre roadside rooms and 5.25 m courtyard rooms share the same furniture.
local Doors = require("games.linden.placements.motel.doors")
local Rooms = {}
local floor = .01

local function flowers(site, x, z, top)
    site:place("motel_krug", {x = x, z = z, altitude = top})
    site:place("motel_strauss", {x = x, z = z, altitude = top + .252})
end

function Rooms.planter(site, x, z)
    site:place("motel_kuebel", {x = x, z = z, lift = floor})
    site:place("motel_strandrose", {x = x, z = z, lift = floor + .455})
end

-- The jug stays in the centre. Leave its handle on the right and the reader's things to the left.
local byWindow = {
    [2]  = {id = "motel_vogelfuehrer", x = -.173, z = -.01, yaw = -177},
    [5]  = {id = "motel_inselkarte", x = .006, z = -.184, yaw = 178},
    [8]  = {id = "motel_brillenetui", x = -.168, z = -.024, yaw = 79},
    [11] = {id = "motel_vogelfuehrer", x = -.173, z = .011, yaw = 3},
    [17] = {id = "motel_inselkarte", x = -.009, z = .184, yaw = -2},
}

local function sideTable(site, x, z, index)
    local support = site:place("motel_beistelltisch", {x = x, z = z, lift = floor})
    local top = support.y + .557
    flowers(site, x, z, top)
    local prop = byWindow[index]
    if prop then
        site:place(prop.id, {x = x+prop.x, z = z+prop.z, yaw = prop.yaw, altitude = top})
    end
end

local function nightstand(site, x, z, yaw, index)
    local stand = site:place("motel_nachttisch", {x = x, z = z, yaw = yaw, lift = floor})
    local top = stand.y + .57
    site:place("motel_tischlampe", {x = x, z = z, yaw = yaw, altitude = top})
    if index == 11 then
        local surface = site.world:group({x = stand.x, z = stand.z, yaw = math.deg(stand.yaw)})
        surface:place("motel_brillenetui", {x = -.18, z = .025, yaw = -86, altitude = top})
    end
end

local function pillows(room, x, z, yaw)
    local spot = {x = x, z = z, yaw = yaw, lift = floor + .585}
    room:place("motel_kissen", spot)
    room:place("motel_zierkissen", spot)
end

-- Along the right wall, local +X of the units points towards the window.
local function kitchenette(room, inset)
    local x, z = 2.45 - inset, -3.371
    room:place("motel_spuele", {x = x, z = z-.69, yaw = -90, lift = floor})
    room:place("motel_kochfeld", {x = x, z = z+.06, yaw = -90, lift = floor})
    room:place("motel_kuehlschrank", {x = x, z = z+.75, yaw = -90, lift = floor})
    room:place("motel_haengeschrank", {x = x+.369, z = z, yaw = -90, lift = floor+.9})
    room:place("motel_wasserkessel", {x = x, z = z+.75, lift = floor+.9, yaw = -71})
    for i = 0, 2 do
        room:place("motel_becher", {x = x+.11, z = z-.221+i*.194, yaw = -84, lift = floor+1.5825})
    end
    for _, offset in ipairs({-.154, .154}) do
        for i = 0, 2 do
            room:place("motel_schale", {x = x+.15, z = z+offset, lift = floor+1.892+i*.03})
        end
    end
end

local function duene(room, inset, kitchen, index)
    local bed = inset == 0 and 1.17 or .96
    room:place("motel_doppelbett", {x = bed, z = -5.82, lift = floor})
    for _, x in ipairs({bed-.43, bed+.43}) do pillows(room, x, -6.445) end
    if inset == 0 then nightstand(room, -.09, -6.55) end
    nightstand(room, inset == 0 and 2.43 or 2.16, -6.55, 0, index)
    room:place("motel_kuestenbild", {x = bed, z = -6.991, lift = 1.943, scale = .92})
    if kitchen then
        kitchenette(room, inset)
    else
        room:place("motel_rettungsring", {x = 2.744-inset, z = -3.32, lift = 1.83, yaw = -90})
    end
    room:place("motel_teppich", {x = kitchen and bed-.245 or bed, z = -3.71, lift = floor})
    room:place("motel_sessel", {x = 2.024-inset, z = -1.11, yaw = -133, lift = floor})
    sideTable(room, .91-inset, -.89, index)
end

local function reede(room, inset, index)
    for _, z in ipairs({inset == 0 and -3.38 or -3.08, -5.91}) do
        room:place("motel_einzelbett", {x = 1.67-inset, z = z, yaw = -90, lift = floor})
        pillows(room, 2.295-inset, z, -90)
    end
    nightstand(room, 2.45-inset, -4.64, -90, index)
    room:place("motel_kuestenbild", {x = 2.819-inset, z = -4.64, yaw = -90, lift = 2.023})
    room:place("motel_rettungsring", {x = 1.22, z = -6.912, lift = 1.78})
    room:place("motel_teppich", {x = -.22-inset, z = -3.339, yaw = 90, lift = floor})
    room:place("motel_sessel", {x = .28, z = -1.04, yaw = 141, lift = floor})
    sideTable(room, 1.355, -.9, index)
end

local function bathroom(room, inset)
    room:place("motel_badwand", {x = inset})
    room:place("motel_waschtisch", {x = -2.513+inset, z = -5.052, yaw = 90, lift = .017})
    room:place("motel_spiegel", {x = -2.745+inset, z = -5.052, yaw = 90, lift = 1.564})
    room:place("motel_wc", {x = -1.125+inset, z = -6.595, lift = .017})
    room:place("motel_dusche", {x = -2.279+inset, z = -6.443, lift = .017})
    room:place("motel_handtuchhalter", {x = -.571+inset, z = -5.294, yaw = -90, lift = 1.32})
    room:place("motel_wandleuchte", {x = -2.778+inset, z = -5.052, yaw = 90, lift = 2.21})
end

local function storage(room, inset)
    local x = -2.52+inset
    room:place("motel_kofferablage", {x = x, z = -2.545, yaw = 90, lift = floor})
    room:place("motel_koffer", {x = x, z = -2.545, yaw = 90, lift = floor + .54})
    room:place("motel_kleiderschrank", {x = x, z = -3.775, yaw = 90, lift = floor})
    room:place("motel_waeschestapel", {x = x+.105, z = -3.467, yaw = 90, lift = floor+1.879})
    room:row("motel_kleiderbuegel", {x = x, z = -3.63, dz = .14, count = 3, yaw = 90, lift = floor+1.784})
end

function Rooms.furnish(room, index, variant, compact)
    local inset = compact and .375 or 0
    local door, plate = compact and -1.52 or -1.53, compact and -.552 or -.603
    local corner = compact and (index%10 == 3 or index%10 == 7)
    room:place(("motel_nummer_%02d"):format(index), {x = plate, z = .114, lift = 1.57})
    if variant == "koje" then
        room:place("motel_kuechenschild", {x = plate, z = .114, lift = 1.287})
    end
    room:place("motel_wandleuchte", {x = plate, z = .094, lift = 2.06})
    if compact then
        Doors.place(room, door-.598, index)
    else
        room:place("motel_tuer", {x = door-.598, z = -.044, yaw = 90, lift = floor})
    end
    room:place("motel_fussmatte", {x = door, z = .48, lift = floor})
    local size = compact and .853 or 1
    room:place("motel_vorhaenge", {x = compact and .895 or 1.025, z = -.222,
                                   scale = size, lift = 2.537-2.144*size})
    local bench = compact and (corner and .39 or .815) or .94
    room:place("motel_bank", {x = bench, z = corner and .47 or .615, lift = floor})
    if not corner then Rooms.planter(room, 2.376-inset, .559) end
    room:place("motel_pendelleuchte", {x = .15, z = -2.922, lift = 3.04})
    bathroom(room, inset)
    storage(room, inset)
    if variant == "reede" then reede(room, inset, index) else duene(room, inset, variant == "koje", index) end
end

function Rooms.lobby(site, count)
    site:place("motel_fussmatte", {z = .48, scale = 1.33, lift = floor})
    for _, side in ipairs({-1, 1}) do
        if side > 0 or count <= 6 then Rooms.planter(site, side * 2.192, .57) end
        site:place("motel_wandleuchte", {x = side * 2.801, z = .169, lift = 2.135})
        site:place("motel_kuestenbild", {x = side * 2.819, z = -3.064, yaw = -90 * side, lift = 1.942})
        site:place("motel_sessel", {x = side * 2.038, z = -1.29, yaw = -134 * side, lift = floor})
        sideTable(site, side * 2.302, -2.465)
        site:place("motel_pendelleuchte", {x = side * 1.32, z = -4.339, lift = 3.04})
    end
    site:place("motel_pendelleuchte", {z = -1.472, lift = 3.04})
    local desk = site:place("motel_empfang", {z = -4.675, lift = floor})
    local board = -6.99
    site:place("motel_schluesselbrett", {z = board, lift = 1.646})
    for i = 0, count - 1 do
        site:place("motel_schluessel", {x = (i%5-2)*.432, z = board+.122, scale = .87,
                                        lift = 2.225-math.floor(i/5)*.36})
    end
    site:place("motel_namenszug", {z = -7.02+.053*.78, lift = 2.678, scale = .78})
    local top = desk.y + 1.08
    site:place("motel_glocke", {x = .578, z = -4.454, altitude = top})
    site:place("motel_gaestebuch", {x = -.332, z = -4.487, yaw = -11, altitude = top})
    site:place("motel_fachschluessel", {x = .187, z = -4.402, yaw = -17, altitude = top})
    site:place("motel_inselkarte", {x = 1.094, z = -4.543, yaw = 12, altitude = top})
    flowers(site, -1.392, -4.755, top)
    Rooms.planter(site, -2.232, -6.384)
    site:place("motel_rettungsring", {x = 1.947, z = -6.912, lift = 1.95})
end

return Rooms
