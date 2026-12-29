local Levels = require("games.linden.levels")

-- Space markers by distance along the smoothed ascent, outside the walking lane.
local function markers(objects, points)
    local nextPost = 12
    for i = 2, #points do
        local a, b = points[i-1], points[i]
        local dx, dz = b.x-a.x, b.z-a.z
        local length = math.sqrt(dx*dx+dz*dz)
        while nextPost <= length do
            objects:place("story_wegmarke", {
                x = a.x+(dx*nextPost+dz*2.88)/length, z = a.z+(dz*nextPost-dx*2.88)/length,
                yaw = math.deg(math.atan2(-dx, -dz)),
            })
            nextPost = nextPost+230
        end
        nextPost = nextPost-length
    end
end

-- The straight flight descends north. Keep the centre of the compass free for group photos.
return function(objects, origin, light)
    for _, road in ipairs(require("games.linden.island.roads").all) do
        if road.name == "Bogensteig" then markers(objects, road.points) end
    end
    local site = objects:group(origin)
    local deck = Levels.storey(objects):group(origin)
    local span = site:place("story_bogen", {})
    local stairs = site:place("motel_freitreppe", {yaw = 180})
    Levels.flight(objects, stairs, 2.625/2, .5, 6.38)
    Levels.deck(deck, -6.31, 6.31, 0, 9.89)
    site:place("story_ostkamm", {x = 4.9, z = -7.45, yaw = -155})
    site:place("story_bogenbank", {x = -5.3, z = -6.1, yaw = 132})
    deck:place("story_windsack", {x = 5.57, z = .96})
    deck:place("story_gipfelbuch", {x = -5.57, z = 5.05, yaw = 90})
    deck:place("motel_gaestebuch", {x = -5.46, z = 5.05, yaw = 90, lift = 1.086})
    for side = -1, 1, 2 do
        deck:place("story_bogenbank", {x = side*3.49, z = 2.1, yaw = -side*15})
        deck:place("story_fernrohr", {x = side*3.95, z = 8.76, yaw = side*18})
        for _, z in ipairs({.54, 9.46}) do light(span, side*6, 4.82, z, 4.2, 0xffc777, .61) end
    end
end
