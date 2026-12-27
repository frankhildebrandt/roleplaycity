local Mesh = require("games.linden.character.accessories.mesh")
local gold, bright = 0xe7a444, 0xffdf8d

-- Front depths sampled along the chain and at the pendant for the seven collar cuts.
local depths = {
    {
        {61, 69, 76, 84, 99, 110, 115, 124},
        {77, 95, 102, 110, 120, 128, 130, 139},
        {78, 90, 101, 116, 124, 129, 131, 138},
        {58, 75, 89, 104, 115, 124, 127, 138},
        {59, 78, 86, 97, 106, 113, 116, 124},
        {75, 95, 101, 110, 120, 128, 130, 139},
        {57, 82, 92, 106, 111, 114, 115, 127},
    },
    {
        {72, 92, 98, 104, 113, 121, 123, 130},
        {86, 103, 116, 124, 130, 137, 139, 150},
        {59, 74, 91, 109, 121, 130, 132, 140},
        {48, 66, 83, 106, 123, 132, 134, 142},
        {44, 60, 76, 96, 111, 118, 121, 130},
        {70, 83, 90, 110, 125, 135, 137, 149},
        {56, 70, 84, 100, 112, 121, 124, 134},
    },
}

local function pendant(mesh, depth)
    local z = -depth[8]
    local slope = (depth[8]-depth[7]) / 17
    local function point(h) return {0, -257 + h*slope, z-h} end
    mesh:tube({0, -240, -depth[7]}, point(1), 2.6, gold, 3.6, 8)
    mesh:tube(point(-2), point(1), 13, gold, 13, 20)
    mesh:tube(point(1), point(2), 13, bright, 11.6, 20)
    mesh:tube(point(2), point(2.6), 9.4, 0x18505b, 9.4, 20)
    mesh:tube(point(2.6), point(5), 6.5, bright, 1, 4)
end

local function chain(mesh, body, upper)
    local depth = depths[body][upper]
    local male = body == 1
    local path = {{0, 130, male and -24 or -16}, {30, 134, male and -23 or -14},
                  {male and 55 or 45, 141, 0}, {male and 67 or 53, 150, 31},
                  {male and 62 or 55, 157}, {male and 56 or 52, 170},
                  {48, 185}, {37, 205}, {25, 222}, {12, 235}, {0, 240}}
    for sign = -1, 1, 2 do
        local last
        for i, p in ipairs(path) do
            local point = {p[1]*sign, -p[2], -(p[3] or depth[i-4])}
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

local function kerchief(mesh, body, upper)
    local silk, border, stripe = 0x167073, 0x0d404b, 0xefe1a4
    local shift = upper == 2 and 12 or upper == 3 and 7 or 0
    mesh:loft({
        {-159, 58, 62}, {-159, 94, 97, border}, {-155, 95, 99, stripe}, {-150, 94, 99, silk},
        {-148, 93, 98, stripe}, {-139, 88, 94, silk}, {-137, 84, 90, border}, {-134, 85, 91, silk},
        {-118, 79, 81, silk}, {-115, 76, 79, stripe}, {-115, 37, 43, border},
    }, 36, function(x, y, z, angle)
        local width = body == 2 and upper > 3 and 0.88 or 1
        return {x*width, y + z*0.36 + 6*math.sin(angle*2), z*width-32-shift}
    end)
    local z = (body == 2 and upper > 3 and -124 or -138) - shift
    tail(mesh, {{30, -185, z, 15}, {60, -215, z+3, 17, silk}, {66, -221, z+3, 15, stripe},
                {83, -239, z+3, 1, silk}})
    tail(mesh, {{28, -187, z, 10}, {21, -227, z-2, 20, silk}, {20, -231, z-3, 19, stripe},
                {13, -256, z-10, 1, silk}})
    mesh:oval(30, -185, z-2, 22, 21, 17, border, 12)
    mesh:oval(30, -185, z-4, 14, 23, 18, silk, 12)
end

local function scarf(mesh, body, upper)
    local wool, dark, stripe = 0x3f506b, 0x273446, 0xe3aa64
    mesh:loft({
        {-184, 70, 85}, {-180, 119, 118, dark}, {-169, 122, 122, wool}, {-152, 117, 118, wool},
        {-147, 108, 108, dark}, {-140, 113, 112, wool}, {-126, 111, 108, wool},
        {-111, 103, 99, wool}, {-106, 95, 93, dark}, {-106, 34, 36, dark},
    }, 48, function(x, y, z, angle)
        local fold = (y+146) * 0.3 * math.sin(angle)
        return {x, y + z*0.43 + fold + 5*math.sin(angle*2), z-37}
    end)
    local z = upper == 2 and -197 or body == 1 and -176 or -184
    tail(mesh, {{-36, -169, -110, 30}, {-40, -201, -154, 36, wool}, {-43, -245, -158, 38, wool},
                {-50, -303, z+11, 40, wool},
                {-54, -358, z, 40, wool}, {-54, -364, z, 40, stripe}, {-55, -372, z-1, 40, dark},
                {-55, -385, z-1, 40, stripe}, {-55, -407, z-2, 40, wool}, {-55, -413, z-2, 40, dark}})
end

local styles = {[2] = chain, [3] = kerchief, [4] = scarf}
local necklace = Mesh.cached(function(mesh, style, body, upper) styles[style](mesh, body, upper) end)

return function(renderer, pose, look, upper)
    local body, style = look.body, look.neck
    if style == 3 and upper > 3 then upper = 4 end
    if style == 4 and upper ~= 2 then upper = 1 end
    local key = body * 100 + upper * 10 + style
    local model = necklace(key, style, body, upper)
    local lean = math.max(0, 5 - (look.build or 5))
    local z = body == 1 and (lean * 1.4 - math.abs((look.fitness or 4) - 4) * 1.8) or lean * 3.3
    renderer:attach(model, pose, "spine_03", 0, body == 1 and 1.700 or 1.602, z/1000, 0, 0, 0)
end
