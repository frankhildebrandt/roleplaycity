local Face = require("games.linden.character.face")
local Mesh = require("games.linden.character.accessories.mesh")
local gold, light = 0xe9a551, 0xffdf98

local jewel = Mesh.cached(function(mesh, _, style)
    mesh:tube({0, 0, 2}, {0, 0, -2}, 1.1, gold)
    if style == 2 then
        mesh:tube({0, 0, -0.6}, {0, 0, -2.7}, 5.3, light, 5, 14)
        mesh:oval(0, 0, -2.7, 4.3, 4.3, 3.2, 0xe1f6ff, 8)
    elseif style == 3 then
        -- Turn the hoop across the lobe so its open centre reads from the front and side.
        mesh:loft({
            {-1.6, 10.2, 10.2}, {-1.6, 12, 12, gold}, {-0.7, 13, 13, light},
            {0.7, 13, 13, gold}, {1.6, 12, 12, light}, {1.6, 10.2, 10.2, gold},
            {-1.6, 10.2, 10.2, 0xbc7632},
        }, 24, function(x, y, z) return {y, z-11.5, x-1.6} end)
        mesh:oval(0, 0, -2, 2.7, 3.1, 2.8, light)
    else
        mesh:oval(0, 0, -2, 3.8, 3.8, 2.8, light)
        mesh:tube({0, 0, -3}, {0, -14, -4}, 1, gold)
        mesh:oval(0, -11, -4, 2.1, 2.1, 2.1, light)
        mesh:loft({
            {-32, 0, 0}, {-26, 6, 5, 0x176679}, {-23, 6.7, 5.7, 0x55dacc},
            {-22, 6.7, 5.7, light}, {-14, 2.4, 2, 0x36b1b1}, {-12, 0, 0, gold},
        }, 8, function(x, y, z) return {x, y, z-4} end)
    end
end)

-- Follow the lobe's morph deltas at the piercing on each GLB, including the profile offset.
local profiles = {
    {{79.35, 1657.15, -54.23}, {79.76, 1657.41, -60.20}, {79.86, 1653.79, -54.13}},
    {{75.35, 1544.33, -51.65}, {72.89, 1548.10, -57.42}, {74.77, 1537.21, -55.70}},
}

-- Return the piercing in metres of the bind pose. The finer face adds the same movement for as long as it is worn.
local moved = setmetatable({}, {__mode = "k"})
local function lobe(look)
    local x, y, z = unpack(profiles[look.body][look.profile or 1])
    local ear, age = ((look.ears or 4) - 4) / 3, ((look.age or 1) - 1) / 2
    local round = math.max(0, 5 - (look.shape or 5)) / 4
    local jaw = math.max(0, (look.jaw or 4) - 4) / 3
    if look.body == 1 then
        x, y, z = x + 7.3*round - 0.4*ear, y - 5.5*ear - 1.4*age, z - ear - 0.4*age
    else
        x, y = x + 7.5*round - 0.8*ear, y - 5.8*ear - 1.6*age - 1.1*jaw
        z = z - 2.2*ear - 0.8*age + 0.45*jaw
    end
    x, y, z = x/1000, y/1000, z/1000
    local move = moved[look]
    if not move then
        local field = Face.field(look)
        move = field and {field:at(x, y, z)} or {0, 0, 0}
        moved[look] = move
    end
    return x + move[1], y + move[2], z + move[3]
end

return function(renderer, pose, look)
    if (look.earL or 1) == 1 and (look.earR or 1) == 1 then return end
    local x, y, z = lobe(look)
    if (look.earL or 1) > 1 then
        renderer:attach(jewel(look, look.earL, look.earL), pose, "head", -x, y, z, 0.94, 0, 0)
    end
    if (look.earR or 1) > 1 then
        renderer:attach(jewel(look, look.earR, look.earR), pose, "head", x, y, z, -0.94, 0, 0)
    end
end
