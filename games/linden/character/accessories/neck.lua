local Fit = require("games.linden.character.accessories.fit")
local Mesh = require("games.linden.character.accessories.mesh")
local Coats = require("games.linden.character.coats")
local Costumes = require("games.linden.character.costumes")
local Dresses = require("games.linden.character.dresses")
local Swimwear = require("games.linden.character.swimwear")
local Tops = require("games.linden.character.tops")
local chains = require("games.linden.character.accessories.neck_chains")
local gold, bright = 0xe7a444, 0xffdf8d

-- Front depths in millimetres for each cut. The first nine points trace the chain to its pendant.
-- Only the seven original cuts include the kerchief knot and the lower end of the scarf.
-- The extra rows follow exposed skin, the folded hood and the raised stage collar respectively.
local depths = {
    {
        {66, 78, 77, 78, 85, 99, 104, 108, 129, 132, 167},
        {48, 102, 101, 101, 110, 120, 127, 128, 143, 160, 195},
        {34, 96, 95, 105, 118, 127, 131, 132, 141, 142, 180},
        {34, 62, 83, 92, 105, 116, 124, 127, 141, 134, 183},
        {34, 66, 84, 89, 98, 107, 114, 117, 127, 130, 169},
        {48, 102, 101, 101, 110, 120, 127, 128, 143, 138, 180},
        {34, 79, 87, 99, 110, 114, 117, 118, 130, 130, 176},
        {39, 55, 62, 70, 80, 93, 98, 102, 111},
        {39, 55, 62, 70, 85, 102, 119, 130, 144},
        {39, 55, 62, 70, 94, 121, 127, 136, 137},
    },
    {
        {34, 89, 92, 105, 109, 113, 122, 123, 130, 132, 177},
        {34, 92, 104, 122, 125, 127, 134, 137, 150, 151, 196},
        {34, 77, 77, 89, 111, 118, 132, 133, 142, 142, 181},
        {34, 55, 74, 86, 107, 124, 133, 134, 144, 136, 183},
        {34, 60, 68, 80, 97, 112, 118, 120, 130, 126, 180},
        {34, 90, 93, 95, 112, 125, 134, 137, 150, 137, 181},
        {34, 71, 75, 91, 100, 111, 120, 122, 135, 134, 180},
        {32, 42, 48, 56, 76, 91, 101, 105, 115},
        {32, 42, 48, 56, 84, 105, 121, 133, 149},
        {32, 42, 48, 56, 95, 124, 129, 139, 141},
        {32, 47, 56, 65, 84, 98, 109, 113, 123},
    },
}
local offsets = {
    {
        slim = {0, 0, -1, -1, -4, -6, -7, -7, -6, -5, -6},
        broad = {0, 0, 0, 0, 0, 0, 0, 0, 0, 0, -1},
        soft = {0, 0, 1, 3, 6, 6, 6, 6, 6, 6, 19},
        toned = {0, 0, 0, 0, 1, 3, 4, 4, 5, 4, -2},
    },
    {
        slim = {0, -1, -4, -9, -14, -16, -16, -16, -14, -10, -7},
        broad = {0, 0, 0, 1, 2, 2, 1, 1, 1, 5, 9},
        toned = {0, 0, 0, 0, -1, -1, -1, -1, 0, 0, 0},
    },
}

local function pendant(mesh, depth)
    local z = -depth[9]
    local slope = (depth[9]-depth[8]) / 17
    local function point(h) return {0, -257 + h*slope, z-h} end
    mesh:tube({0, -240, -depth[8]}, point(1), 2.6, gold, 3.6, 8)
    mesh:tube(point(-2), point(1), 13, gold, 13, 20)
    mesh:tube(point(1), point(2), 13, bright, 11.6, 20)
    mesh:tube(point(2), point(2.6), 9.4, 0x18505b, 9.4, 20)
    mesh:tube(point(2.6), point(5), 6.5, bright, 1, 4)
end

local function chain(mesh, body, _, depth)
    local male = body == 1
    local path = {{0, 130, male and -24 or -16}, {30, 134, male and -23 or -14},
                  {male and 55 or 45, 141, 0}, {male and 67 or 53, 150},
                  {male and 62 or 55, 157}, {male and 56 or 52, 170},
                  {48, 185}, {37, 205}, {25, 222}, {12, 235}, {0, 240}}
    for sign = -1, 1, 2 do
        local last
        for i, p in ipairs(path) do
            local point = {p[1]*sign, -p[2], -(p[3] or depth[i-3])}
            if last then
                mesh:tube(last, point, 1.9, gold)
                mesh:oval(point[1], point[2], point[3], 2.4, 2.4, 2.4, bright, 6)
            end
            last = point
        end
    end
    pendant(mesh, depth)
end

-- Fold each loose end lengthwise. Both faces are visible where it leaves the knot.
local function tail(mesh, rows)
    local last, inside
    for _, row in ipairs(rows) do
        local x, y, z, w, color = unpack(row)
        local line = {{x-w, y-3, z}, {x-w*0.3, y, z-4}, {x+w*0.4, y+1, z}, {x+w, y+4, z-3}}
        local back = {}
        for i, p in ipairs(line) do back[i] = {p[1], p[2], p[3]+4} end
        if last then
            mesh:strip(line, last, color)
            mesh:strip(inside, back, color)
            mesh:strip({back[1], line[1]}, {inside[1], last[1]}, color)
            mesh:strip({line[4], back[4]}, {last[4], inside[4]}, color)
        end
        last, inside = line, back
    end
    mesh:strip(inside, last, rows[#rows][5])
end

local function kerchief(mesh, body, upper, depth)
    local silk, border, stripe = 0x167073, 0x0d404b, 0xefe1a4
    local shift = upper == 2 and 12 or upper == 3 and 7 or 0
    local width = body == 2 and upper > 3 and 0.88 or 1
    local pull = math.max(0, depth[10] - 32 - shift - 99*width)
    mesh:loft({
        {-159, 58, 62}, {-159, 94, 97, border}, {-155, 95, 99, stripe}, {-150, 94, 99, silk},
        {-148, 93, 98, stripe}, {-139, 88, 94, silk}, {-137, 84, 90, border}, {-134, 85, 91, silk},
        {-118, 79, 81, silk}, {-115, 76, 79, stripe}, {-115, 37, 43, border},
    }, 36, function(x, y, z, angle)
        local front = pull * math.max(0, -z/99)^2
        return {x*width, y + z*0.36 + 6*math.sin(angle*2), z*width-32-shift-front}
    end)
    local z = -depth[10]
    tail(mesh, {{30, -185, z, 15}, {60, -215, z+3, 17, silk}, {66, -221, z+3, 15, stripe},
                {83, -239, z+3, 1, silk}})
    tail(mesh, {{28, -187, z, 10}, {21, -227, z-2, 20, silk}, {20, -231, z-3, 19, stripe},
                {13, -256, z-10, 1, silk}})
    mesh:oval(30, -185, z-2, 22, 21, 17, border, 12)
    mesh:oval(30, -185, z-4, 14, 23, 18, silk, 12)
end

local function scarf(mesh, _, upper, depth)
    local wool, dark, stripe = 0x3f506b, 0x273446, 0xe3aa64
    mesh:loft({
        {-184, 70, 85}, {-180, 119, 118, dark}, {-169, 122, 122, wool}, {-152, 117, 118, wool},
        {-147, 108, 108, dark}, {-140, 113, 112, wool}, {-126, 111, 108, wool},
        {-111, 103, 99, wool}, {-106, 95, 93, dark}, {-106, 34, 36, dark},
    }, 48, function(x, y, z, angle)
        local fold = (y+146) * 0.3 * math.sin(angle)
        return {x, y + z*0.43 + fold + 5*math.sin(angle*2), z-37}
    end)
    local z = -depth[11]
    local chest = upper == 2 and -167 or -154
    tail(mesh, {{-36, -169, -110, 30}, {-40, -201, chest, 36, wool}, {-43, -245, chest, 38, wool},
                {-50, -303, z+11, 40, wool},
                {-54, -358, z, 40, wool}, {-54, -364, z, 40, stripe}, {-55, -372, z-1, 40, dark},
                {-55, -385, z-1, 40, stripe}, {-55, -407, z-2, 40, wool}, {-55, -413, z-2, 40, dark}})
end

-- Open jackets expose the shirt. Bare necklines need the shallower contour of the chest.
local function neckline(look, upper)
    if look.studio or look.duty then return upper end
    if look.neck >= 9 then
        if (look.swim or 1) > 1 then return Swimwear.openings[look.swim] and 8 or upper end
        if (look.costume or 1) > 1 then return Costumes.openings[look.costume] and 8 or upper end
        if (look.dress or 1) > 1 then return Dresses.openings[look.dress] and 8 or 4 end
    end
    if Coats.closed[look.coat] then return look.coat <= 10 and 9 or 10 end
    if (look.dress or 1) > 1 or (look.costume or 1) > 1 or (look.swim or 1) > 1 then return upper end
    if (look.top or 1) > 1 then
        if Tops.openings[look.top] then return 8 end
        return look.body == 2 and 11 or 4
    end
    if look.outfit == 2 or look.outfit == 3 or look.outfit == 8 then return 8 end
    return look.outfit or upper
end

local styles = {[2] = chain, [3] = kerchief, [4] = scarf}
local necklace = Mesh.cached(function(mesh, look, upper, far)
    local body = look.body
    local depth = Fit.section(look, depths[body][upper], offsets[body])
    if look.neck >= 5 then return chains(mesh, look, depth, far) end
    styles[look.neck](mesh, body, upper, depth)
end)

return function(renderer, pose, look, upper, far)
    if look.neck >= 5 then upper = neckline(look, upper) end
    local key = Fit.key(look, upper, look.neck, look.neck >= 5 and (look.fullness or 5) or 0,
                        look.neck >= 5 and far and 1 or 0)
    local model = necklace(look, key, upper, far)
    renderer:attach(model, pose, "spine_03", 0, look.body == 1 and 1.700 or 1.602, 0, 0, 0, 0)
end
