local Rooms = {}

function Rooms.curtains(place, model, x, z, yaw, half, lift, scale)
    local angle = math.rad(yaw)
    for _, dx in ipairs({-half, half}) do
        place(model, x+math.cos(angle)*dx, z-math.sin(angle)*dx, yaw, lift, scale)
    end
end

function Rooms.bedside(place, x, z, yaw)
    place("motel_nachttisch", x, z, yaw)
    place("motel_tischlampe", x, z, yaw, .57)
end

function Rooms.flowers(place, x, z, height)
    place("blumenvase", x, z, 0, height)
    place("tulpen", x, z, 0, height+.084)
end

function Rooms.dinner(place, x, z, yaw, top)
    local dir = yaw == 0 and 1 or -1
    place("restaurant_teller", x, z, yaw, top)
    place("restaurant_gabel", x+.187*dir, z, yaw, top)
    place("restaurant_messer", x-.187*dir, z, yaw, top)
    place("restaurant_glas", x-.203*dir, z+.159*dir, yaw, top)
end

return Rooms
