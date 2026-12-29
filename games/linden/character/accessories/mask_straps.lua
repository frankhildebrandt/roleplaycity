local Straps = {}

local function bind(mesh, points, radius, color)
    for i = 2, #points do mesh:tube(points[i-1], points[i], radius, color, nil, 5) end
end

function Straps.loops(mesh, top, bottom, shape, color)
    local shift = shape.female and 8 or 0
    local x = 79 + shape.width
    for sign = -1, 1, 2 do
        local i = sign > 0 and #top or 1
        bind(mesh, {
            top[i], {x*sign, -16, -74+shift}, {x*sign, 4, -57+shift},
            {68*sign, -4, -30+shift}, {68*sign, -42, -39+shift},
            {(x-6)*sign, -52, -59+shift}, bottom[i],
        }, 1.65, color)
    end
end

-- Continue the kerchief below the ears and tie it behind the head.
function Straps.wrap(mesh, rows, width, fabric, edge)
    local last
    for i, row in ipairs(rows) do
        local t = (i-1) / (#rows-1)
        local y, x = -54 - 36*t, 77 + width - 6*t
        local line = {
            row[#row], {x, y+5, -71}, {x-2, y, -39}, {x-11, y, -8}, {x-31, y+4, 17},
            {0, y+9, 33}, {31-x, y+4, 17}, {11-x, y, -8}, {2-x, y, -39}, {-x, y+5, -71}, row[1],
        }
        if last then mesh:strip(line, last, i == #rows and edge or fabric) end
        last = line
    end
    mesh:oval(0, -63, 34, 17, 15, 13, edge)
    mesh:tube({0, -65, 36}, {27, -96, 43}, 11, fabric, 1)
    mesh:tube({0, -65, 36}, {-19, -108, 40}, 10, fabric, 1)
end

-- Turn an elastic or textile strip around the measured back of the head.
local function arc(panel, right, left, back, width, level, rise, taper)
    local line = {right}
    local steps = panel.far and 10 or 24
    for i = 0, steps do
        local a = 1.94*(1-2*i/steps)
        local side = math.max(0, (math.abs(a)-1.52)/0.42)
        local y = level-rise*side*side
        local bulge = level < 0 and math.abs(a) > math.pi/2 and 20 or taper
        local x = (width + bulge*math.sin(a*2)^2)*math.sin(a)
        line[#line+1] = {x, y, (back+46)*math.cos(a)-46}
    end
    line[#line+1] = left
    return line
end

-- Two separate elastic bands join the cheek tabs above and below the ears.
function Straps.harness(panel, color, gauge)
    local shape = panel.shape
    for _, v in ipairs({0.18, 0.79}) do
        local high = v < 0.5
        local w = high and 77+8*shape.round or shape.neck+2+shape.width*0.38+2*shape.square
        local back = high and shape.rear+6 or shape.nape+3
        local line = arc(panel, panel:at(1, v), panel:at(-1, v), back, w,
                         high and 11 or -67, high and 26 or 2, high and 8 or -7)
        local low, top = {}, {}
        for i, p in ipairs(line) do
            low[i], top[i] = {p[1], p[2]-gauge, p[3]}, {p[1], p[2]+gauge, p[3]}
        end
        panel.mesh:strip(low, top, color)
        if not panel.far then panel.mesh:strip(top, low, color) end
    end
end

-- Two folded tails fall at different angles under a narrow, tightly gathered knot.
local function tie(mesh, z, cloth, edge)
    for sign = -1, 1, 2 do
        local length = sign == 1 and 31 or 43
        mesh:loft({
            {0, 0, 0}, {2, 8, 1.7, edge}, {5, 9, 2, edge}, {14, 11, 3, cloth},
            {22, 10, 4, cloth}, {28, 8, 4, cloth}, {length, 6, 4, cloth},
        }, 8, function(x, y, d)
            local t = 1-y/length
            return {x+sign*(4+16*t), -69-length*t+sign*x*0.5, z+5+d+7*math.sin(t*2.7)}
        end)
        mesh:oval(8*sign, -69, z+2, 11, 13, 9, cloth)
    end
    mesh:oval(0, -68, z+2, 9, 16, 13, edge)
end

-- A scarf ends in a loose knot. The continuous gaiter widens towards the shirt collar.
function Straps.cowl(panel, cloth, edge, gaiter)
    local mesh, rows, shape = panel.mesh, panel.rows, panel.shape
    local last
    local knot = shape.nape+9
    for i, row in ipairs(rows) do
        local t = (i-1)/(#rows-1)
        local fold = 1.7*math.sin(4*math.pi*t)
        local width = shape.neck+9+shape.width*0.4+3*shape.square+fold-6*t
        local back = knot+fold+(gaiter and 10*t^3 or 0)
        local line = arc(panel, row[#row], row[1], back, width, -53-(gaiter and 61 or 32)*t, 3+t*4, -2)
        if last then mesh:strip(line, last, i == #rows and edge or cloth) end
        last = line
    end
    if gaiter then return end
    if panel.far then mesh:oval(0, -68, knot, 17, 15, 13, edge, 6)
    else tie(mesh, knot, cloth, edge) end
end

Straps.bind = bind
return Straps
