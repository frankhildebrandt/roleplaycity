local Rooms = {}

-- Put the shower screen between the shower and the WC, even in the west wing.
function Rooms.bath(place, light, side, back)
    local x = side*3.715
    local left, right = x-1.515, x+1.515
    local z = back+2.35
    place("motel_dusche", left+.616, back+.578)
    place("polizei_wc", right-.732, back+.428)
    place("polizei_papierhalter", right-.005, back+1.024, -90, .661)
    place("motel_waschtisch", right-.262, z, -90)
    place("motel_spiegel", right-.038, z, -90, 1.61)
    place("motel_handtuchhalter", left+.01, z, 90, 1.394)
    local lamp = place("moewenhof_leuchte", x, back+1.827, 0, 3.028)
    light(lamp, -.34, 0, 3.86, 0xfff3d9, .49)
end

function Rooms.kitchen(place, side, front, breakfast)
    local x, z = side*4.33, front-.656
    place("polizei_kuehlschrank", side*2.661, front-.691, 180)
    place("moewenhof_kueche", x, z, 180)
    if breakfast then
        place("shop_tee", x+.074, z+.188, 167, .938)
        place("shop_konfituere", x+.267, z+.193, -146, .938)
        place("polizei_becher", x+.156, z-.066, 156, .938)
    else
        place("restaurant_topf", x+.827, z, 178, .964)
        place("restaurant_brett", x+.184, z-.031, 180, .938)
        place("restaurant_zitrone", x+.177, z-.044, 16, .982)
    end
end

-- Beds keep their catalogue pivot, mattress datum and both pillow lanes for E.
function Rooms.bed(place, light, x, z, yaw, single)
    local c, s = math.cos(math.rad(yaw)), math.sin(math.rad(yaw))
    local function onBed(id, u, v, lift)
        return place(id, x+c*u+s*v, z-s*u+c*v, yaw, lift)
    end
    onBed(single and "motel_einzelbett" or "motel_doppelbett", 0, 0)
    for side = single and 1 or -1, 1, 2 do
        local u = single and 0 or side*.43
        onBed("motel_kissen", u, -.625, .585)
        onBed("motel_zierkissen", u, -.625, .585)
        local offset = single and .931 or side*1.26
        onBed("motel_nachttisch", offset, -.73)
        local lamp = onBed("motel_tischlampe", offset, -.73, .57)
        light(lamp, .383, .259, 2.66, 0xffc583, .43)
    end
end

function Rooms.desk(place, light, x, z)
    place("polizei_schreibtisch", x, z)
    place("polizei_drehstuhl", x, z+.945, 180)
    place("moewenhof_seekarte", x-.022, z+.038, -9, .761)
    place("polizei_becher", x-.508, z+.166, -29, .761)
    local lamp = place("polizei_schreibtischlampe", x+.674, z-.14, -38, .761)
    light(lamp, .329, .314, 2.28, 0xffdca4, .39)
end

function Rooms.ceiling(place, light, x, z, colour)
    local lamp = place("moewenhof_leuchte", x, z, 0, 3.028)
    light(lamp, -.343, 0, 5.68, colour, .565)
end

function Rooms.reading(place, light, x, z)
    local lamp = place("moewenhof_stehlampe", x, z)
    light(lamp, 1.184, 0, 3.47, 0xffcc88, .53)
end

return Rooms
