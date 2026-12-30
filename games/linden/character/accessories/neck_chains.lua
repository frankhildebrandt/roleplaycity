local pendants = require("games.linden.character.accessories.neck_pendants")
local lotfaden = require("games.linden.character.accessories.lotfaden.neck")
local salzgold = require("games.linden.character.accessories.salzgold.neck")
local street = require("games.linden.character.accessories.street_chains")
local steel, light = 0x82949e, 0xe9f8ff
local gold, shine = 0xc98a3b, 0xffdd85

-- Tilt alternate links around the tangent, keeping the opening hollow through all four bevels.
local function link(mesh, p, x, y, z, half, tilt)
    local planar = math.sqrt(x*x+y*y)
    local a, b = -y/planar, x/planar
    local u, v = -b*z, a*z
    local function place(dx, dy, dz)
        local side, normal = .8*dz + tilt*dy, tilt*dz - .8*dy
        return {p[1]+x*dx+a*side+u*normal, p[2]+y*dx+b*side+v*normal, p[3]+z*dx+planar*normal}
    end
    mesh:loft({
        {-1.65, half, 4.9}, {0, half+1.7, 6.6, light}, {1.65, half, 4.9, steel},
        {0, half-1.7, 3.2, 0x566373}, {-1.65, half, 4.9, steel},
    }, 10, place)
end

-- Space links and pearls by physical length so the thickest coat still has an unbroken strand.
local function strand(mesh, cut, a, b, tilt)
    local x, y, z = b[1]-a[1], b[2]-a[2], b[3]-a[3]
    local length = math.sqrt(x*x+y*y+z*z)
    local radius = 3.2 + math.max(0, -a[2]-150)*.025
    local count = math.max(1, math.floor(.5 + length / (cut == 5 and 13 or 2*radius)))
    if cut == 7 then mesh:tube(a, b, 1.4, gold) end
    for i = 1, count do
        local f = (i-.5)/count
        local p = {a[1]+x*f, a[2]+y*f, a[3]+z*f}
        if cut == 5 then
            link(mesh, p, x/length, y/length, z/length, length/(2*count)+2.5, tilt)
        else
            mesh:oval(p[1], p[2], p[3], radius, radius, radius, tilt > 0 and 0xffedce or 0xfff9ef, 8)
        end
        tilt = -tilt
    end
    return tilt
end

local function cord(mesh, a, b)
    mesh:tube(a, b, 4.5, 0x153b5c, nil, 8)
    mesh:oval(b[1], b[2], b[3], 4.6, 4.6, 4.6, 0x163b59, 8)
    mesh:tube({a[1], a[2]+2, a[3]-3}, {b[1], b[2]+2, b[3]-3}, 2.8, 0xf77423)
end

-- Turn the bevel around the nape so the collar keeps its thickness even along the sides.
local function collar(mesh, a, b, sign, far)
    local function row(p)
        local x, y, z = unpack(p)
        local r = math.sqrt(x*x+(z+24)^2)
        local dx, dz = x*3/r, (z+24)*3/r
        local bottom = {x, y-8, z}
        return {bottom, {x+dx,y-6,z+dz}, {x+dx,y+6,z+dz}, {x,y+8,z},
                {x-dx,y+6,z-dz}, {x-dx,y-6,z-dz}, bottom}
    end
    local left, right = row(a), row(b)
    if sign > 0 then mesh:strip(left, right, gold) else mesh:strip(right, left, gold) end
    if far then return end
    mesh:tube(left[2], right[2], 1.5, shine)
    mesh:tube(left[3], right[3], 1.5, shine)
    mesh:tube(right[2], right[3], 1.3, shine)
end

-- Beyond four metres the strand is only a few pixels wide. Retain the clasp and the silhouette.
local strandColors = {[5] = 0xb9cbd1, [6] = 0xe66a28, [7] = 0xfff1de}

-- The strand crosses the shoulder above the collarbone. The last three stops fit the different clasps.
local ends = {[5] = 9, [6] = 10, [7] = 11, [8] = 9}
return function(mesh, look, depth, far)
    local male = look.body == 1
    local route = {{0, 121, male and 27 or 21}, {male and 36 or 29, 125, male and 23 or 18},
                   {male and 67 or 49, male and 127 or 131, male and 7 or 3},
                   {male and 73 or 54, 144},
                   {male and 62 or 50, 157}, {male and 56 or 50, 170}, {48, 185},
                   {37, 205}, {25, 222}, {12, 235}, {0, 240}}
    local cut, mass = look.neck, ((look.fullness or 5)-5)/4
    if mass < 0 then mass = mass*.2 end
    for i = 1, 9 do
        local reach = math.min(1, math.max(0, (depth[i]-36)/85))
        depth[i] = depth[i] + 4 + reach*mass*(17 + i*1.6)
    end
    for i, p in ipairs(route) do
        p[1] = p[1] * (1 + mass*.18*math.min(1, p[1]/55))
        p[2], p[3] = -p[2], p[3] and p[3]+mass*10 or -depth[i-3]
    end
    if cut >= 17 then return street(mesh, look, route, depth, far, strand) end
    if cut >= 13 then return salzgold(mesh, look, route, depth, far, mass, strand) end
    if cut >= 9 then return lotfaden(mesh, look, route, depth, far, mass) end
    -- Equal depths on the shorter rig can put two vertical collar edges on the same line.
    if cut == 8 and not male and route[5][3] == route[6][3] then
        route[6][1] = (route[5][1] + route[7][1])/2
    end
    for sign = -1, 1, 2 do
        local last, tilt = nil, sign*.6
        for i = 1, ends[cut] do
            local x, y, z = unpack(route[i])
            local point = {sign*x, y, z}
            if i == 9 and cut == 5 then point = {sign*24, -223-sign*3, -depth[7]-4} end
            if i == 9 and cut == 8 then point = {sign*24, -222, -depth[7]-4} end
            if i == 10 and cut == 6 then point = {sign*12, -235, -depth[8]} end
            if last then
                if cut == 8 then collar(mesh, last, point, sign, far)
                elseif far then mesh:tube(last, point, 4, strandColors[cut])
                elseif cut == 6 then cord(mesh, last, point)
                else tilt = strand(mesh, cut, last, point, tilt) end
            end
            last = point
        end
    end
    pendants[cut](mesh, depth)
end
