-- Numbering follows the U clockwise, starting on the street at the left gable.
local Levels = require("games.linden.levels")
local Rooms = require("games.linden.placements.motel.rooms")
local width, span = 5.25, 2.625
local back, front = -4.38, 11.37
local west, east = -3, 24
local standard = {"koje", "reede", "duene", "reede", "duene", "duene", "reede", "duene", "reede", "koje"}

local function bay(i)
    if i <= 3 then return west, front-(i-.5)*width, 90 end
    if i <= 7 then return 3+(i-3.5)*width, back, 0 end
    return east, back+(i-7.5)*width, -90
end

-- Keep upper and lower transforms identical, including in rotated and repeated buildings.
local function pair(base, upper, i, variants)
    local x, z, turn = bay(i)
    local shell = base:place("motel_zimmermodul", {x = x, z = z, yaw = turn})
    base:place("motel_gesims", {x = x, z = z, yaw = turn})
    upper:place("motel_zimmermodul", {x = x, z = z, yaw = turn})
    upper:place("motel_zimmerdach", {x = x, z = z, yaw = turn})
    local origin = {x = shell.x, z = shell.z, yaw = math.deg(shell.yaw)}
    Rooms.furnish(base.world:group(origin), i, variants and variants[i] or standard[i], true)
    Rooms.furnish(upper.world:group(origin), i+10, variants and variants[i+10] or standard[i], true)
end

local function flowerbox(site, x, z, bottom)
    site:place("motel_blumenkasten", {x = x, z = z, lift = bottom})
    for i = -1, 1 do
        local rose = site:place("motel_strandrose", {x = x+i*.517, z = z, lift = bottom+.235, yaw = i*73, scale = .647})
        rose.fixed = true
    end
end

local function lobby(base, upper)
    local hall = base:place("motel_halle", {z = back})
    Rooms.lobby(base.world:group({x = hall.x, z = hall.z, yaw = math.deg(hall.yaw)}), 20)
    base:place("motel_hallengesims", {z = back})
    base:place("motel_vorhalle", {z = back})
    base:place("motel_rezeptionsschild", {x = 1.02, z = back+span+.165, lift = 3.275})
    upper:place("motel_turm", {z = back})
    upper:place("motel_wappen", {z = back+.234, lift = 3.893})
    upper:place("motel_namenszug", {z = back+.381, lift = 1.686, scale = 1.43})
    upper:place("motel_bruestung", {x = 1.3125, z = back+span-.082})
    base:place("motel_leuchtschild", {x = 2.591, z = 10.515, yaw = 10})
end

-- The two stair openings replace complete half-bays of railing.
local function gallery(base, upper)
    base:row("motel_laubengang", {x = 3+span/2, z = back, count = 8, dx = span})
    for i = 0, 6 do
        local x = 3+(i+.5)*span
        if i == 0 or i == 5 then
            local stairs = base:place("motel_freitreppe", {x = x, z = back+span})
            Levels.flight(base.world, stairs, span/2, .5, 6.38)
            upper:place("motel_treppenschild", {x = x, z = back+span-.19, lift = 2.392})
            for _, side in ipairs({-1, 1}) do
                local edge = x+side*1.352
                base:place("motel_rettungsring", {x = edge, z = -.585, lift = 1.65, yaw = 90*side})
                Rooms.planter(base, x+side*1.845, 4.528)
            end
        else
            upper:place("motel_gelaender", {x = x, z = back+span-.082})
            if i%2 == 1 then flowerbox(upper, x, back+span+.142, .423) end
        end
    end
    for _, x in ipairs({3, 8.25, 13.5, 18.75}) do
        base:place("motel_pfeiler", {x = x, z = back+span-.25})
    end
end

local function wing(base, upper, x, direction)
    local angle = direction*90
    local start = back+span
    base:row("motel_laubengang", {x = x, z = start+span/2, yaw = angle, count = 5, dz = span})
    upper:row("motel_gelaender", {x = x+direction*(span-.082), z = start+span/2,
                                 yaw = angle, count = 5, dz = span})
    upper:place("motel_gelaender", {x = x+direction*span/2, z = front-.082})
    for _, i in ipairs({0, 1, 3, 5}) do
        local depth = i == 5 and .61 or .16
        base:place("motel_pfeiler", {x = x+direction*2.166, z = start+i*span-depth, yaw = angle})
    end
    local endX = x-direction*3.55
    local sign = direction == 1 and "motel_wegweiser_west" or "motel_wegweiser_ost"
    base:place(sign, {x = endX, z = front+.083, lift = 1.865})
    flowerbox(base, endX-.903, front+.252, .515)
    flowerbox(base, endX+.903, front+.252, .515)
    upper:place("motel_wappen", {x = endX, z = front+.059, lift = 1.98, scale = 1.35})
    upper:place("motel_namenszug", {x = endX, z = front+.053, lift = .764, scale = 1.43})
    for _, side in ipairs({-1, 1}) do
        base:place("motel_wandleuchte", {x = endX+side*2.619, z = front+.096, lift = 2.203})
    end
end

return function(objects, origin, variants)
    objects.motelDoors = objects.motelDoors or {}
    local base = objects:group(origin)
    local upper = Levels.storey(objects):group(origin)
    Levels.deck(upper, west, east, back-7.2, back+span)
    Levels.deck(upper, west-7.2, west+span, back, front)
    Levels.deck(upper, east-span, east+7.2, back, front)
    lobby(base, upper)
    for i = 1, 10 do pair(base, upper, i, variants) end
    gallery(base, upper)
    wing(base, upper, west, 1)
    wing(base, upper, east, -1)
end
