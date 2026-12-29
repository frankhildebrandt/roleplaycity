local pendants = require("games.linden.character.accessories.salzgold.pendants")
local Parts = require("games.linden.character.accessories.salzgold.parts")
local styles = {
    [13] = {width = 6, drop = 222, radius = 2.45, color = 0x50262a, thread = 0xc98a3b, wraps = {7}},
    [14] = {width = 8, drop = 235, radius = 4.35, color = 0xb9cbd1},
    [15] = {width = 0, drop = 235, radius = 1.15, color = 0xa2b4c3},
    [16] = {width = 0, drop = 235, radius = 2.83, color = 0x137272, thread = 0xfa6e35, wraps = {5, 8}},
}

-- Thread the ball chain by length so every bend has a bead and no exposed gaps.
local function beads(mesh, a, b)
    local x, y, z = b[1]-a[1], b[2]-a[2], b[3]-a[3]
    local n = math.max(1, math.floor(math.sqrt(x*x+y*y+z*z)/5.7+.5))
    for i = 1, n do
        local t = i/n
        mesh:oval(a[1]+x*t, a[2]+y*t, a[3]+z*t, 2.3, 2.3, 2.3, 0xd5e4ec, 6)
    end
end

local function between(a, b, t)
    return {a[1]+(b[1]-a[1])*t, a[2]+(b[2]-a[2])*t, a[3]+(b[3]-a[3])*t}
end

local function binding(mesh, a, b, color)
    for i = 0, 3 do
        local t = .25+.115*i
        mesh:tube(between(a, b, t), between(a, b, t+.1), 3.65, i == 2 and 0xffe6a3 or color, nil, 10)
    end
end

-- Round the bends without moving the straight section inside each binding.
local function cord(mesh, path, style)
    local closed = style.width == 0
    local curve = {path[1]}
    for i = 2, #path-1 do
        curve[#curve+1] = between(path[i], path[i-1], .23)
        curve[#curve+1] = between(path[i], path[i+1], .23)
    end
    if not closed then curve[#curve+1] = path[#path] end
    Parts.wire(mesh, nil, curve, style.radius, style.color, closed)
    local nape = (#path+1)/2
    for _, offset in ipairs(style.wraps) do
        for side = -1, 1, 2 do
            local i = nape + side*offset
            binding(mesh, path[i], path[i+side], style.thread)
        end
    end
end

-- Keep the measured shoulder contour, then shorten the fall to meet the slider, hasp or eye.
return function(mesh, look, route, depth, far, mass, strand)
    local cut, male = look.neck, look.body == 1
    local style = styles[cut]
    route[1][3] = (male and 25 or 18.5) + 8*mass
    route[2][3] = (male and 22 or 16) + 8*mass
    route[3][1] = male and 63+11*mass or 49+9*mass
    if male then route[4][1] = 76+13*mass end
    route[9] = {cut == 13 and 18 or 25, cut == 13 and -216 or -222, -depth[6]}
    route[10], route[11] = {style.width, -style.drop, -depth[7]}, nil
    table.insert(route, 4, {male and 77+14*mass or 54+10*mass, -135, -12})
    local path, tilt = {}, .6
    for i = #route, 2, -1 do
        local x, y, z = unpack(route[i])
        path[#path+1] = {-x, y, z}
    end
    for _, p in ipairs(route) do path[#path+1] = p end
    if not far and style.wraps then
        cord(mesh, path, style)
    else
        for i = 2, #path do
            local a, b = path[i-1], path[i]
            if not far and cut == 14 then tilt = strand(mesh, 5, a, b, tilt)
            else mesh:tube(a, b, style.radius, style.color) end
            if not far and cut == 15 then beads(mesh, a, b) end
        end
    end
    local slope = math.min(.9, math.max(.26, (depth[9]-depth[7])/(257-style.drop)))
    local c = 1/math.sqrt(1+slope*slope)
    local function point(x, down, out)
        return {x, -style.drop+c*(slope*out-down), -depth[7]-c*(out+slope*down)}
    end
    pendants[cut](mesh, point, far)
    if not far and mesh.geometry.smooth then mesh.geometry:smooth(34) end
end
