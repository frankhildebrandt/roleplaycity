local Materials = require("games.linden.scenery.materials")
local Seam = {}

-- A measuring mesh or an older renderer only accepts single-colour triangles.
local function blend(k, fallback, a, b, c)
    if k.g and k.g.vertexColors then return k.g:vertexColors(a, b, c) end
    return fallback
end

-- Follow a stain or a hairline across either surface. Each row specifies its
-- signed distance from the joint, centre and half-width, in metres.
function Seam.vein(k, offset, core, edge, rows)
    local outer = blend(k, core, core, edge, edge)
    local inner = blend(k, core, core, core, edge)
    local reverse = blend(k, core, core, edge, core)
    local x, y, z, width
    for _, row in ipairs(rows) do
        local u, r = row[2], row[3] or 0
        local h, d = math.max(offset, row[1]), math.max(offset, -row[1])
        if width then
            if width > 0 then
                k:tri(x,y,z, u-r,h,d, x-width,y,z, outer)
                k:tri(x,y,z, x+width,y,z, u+r,h,d, outer)
            end
            if r > 0 then
                k:tri(u,h,d, u-r,h,d, x,y,z, width > 0 and reverse or outer)
                k:tri(u,h,d, x,y,z, u+r,h,d, width > 0 and inner or outer)
            end
        end
        x, y, z, width = u, h, d, r
    end
end

-- Salts collect on a low ridge where the stone dries. Each station gives its X,
-- the heights of the ridge and its feathered edge, then optional base and ridge colours.
function Seam.bloom(k, wall, base, salt, stations)
    local x, y, h, foot, ridge
    for _, station in ipairs(stations) do
        local u, v, t = unpack(station)
        local low, high = station[4] or base, station[5] or salt
        if x then
            k:tri(x,0,0.002, u,0,0.002, u,v,0.004, blend(k, low, foot, low, high))
            k:tri(x,0,0.002, u,v,0.004, x,y,0.004, blend(k, high, foot, high, ridge))
            k:tri(x,y,0.004, u,v,0.004, u,t,0, blend(k, high, ridge, high, wall))
            k:tri(x,y,0.004, u,t,0, x,h,0, blend(k, wall, ridge, wall, wall))
        end
        x, y, h, foot, ridge = u, v, t, low, high
    end
end

-- A stroke folds at the foot of the wall. Each row gives the distance (negative on the
-- pavement, positive up the wall) and the left and right edges, or a single pointed end.
function Seam.fold(k, offset, color, rows)
    local left, right, y, z
    for _, row in ipairs(rows) do
        local a, b = row[2], row[3] or row[2]
        local h, d = math.max(offset, row[1]), math.max(offset, -row[1])
        if left then
            if left < right then k:tri(left,y,z, right,y,z, b,h,d, color) end
            if a < b then k:tri(left,y,z, b,h,d, a,h,d, color) end
        end
        left, right, y, z = a, b, h, d
    end
end

-- Two facets per loose scale. The back edge stays in the wall or paving,
-- the lifted edge stays below the rain ripples.
function Seam.flecks(k, color, chips, shade)
    shade = shade or color-0x181608
    local lip = blend(k, color, shade, color, color)
    local top = blend(k, color, shade, color, shade)
    for i, chip in ipairs(chips) do
        local x, y, r = unpack(chip)
        local h, skew = r*(0.32+i%3*0.13), (i%5-2)*0.23*r
        local u, v = x+r*0.78, y+h*(i%2*0.77-0.31)
        local d = math.min(0.008, r*0.83)
        if y > 0 then
            k:tri(x-r,y,0, x+skew,y-h,d, u,v,d*0.76, lip)
            k:tri(x-r,y,0, u,v,d*0.76, x-skew,y+h,0, top)
        else
            k:tri(x-r,0,-y, x+skew,d,h-y, u,d*0.76,-v, lip)
            k:tri(x-r,0,-y, u,d*0.76,-v, x-skew,0,-y-h, top)
        end
    end
end

-- A ragged footprint, a sloping shoulder and a crown, all seated on the pavement.
local function mound(k, edge, x, z, radius, height, tint, crown, turn)
    local angle = math.rad(turn)
    local cos, sin = radius*math.cos(angle), radius*math.sin(angle)
    local function point(p)
        local u, v = p[1]*cos+p[2]*sin, p[2]*cos-p[1]*sin
        return x+u, z+v, x+u*0.68, height*p[3], z+v*0.69
    end
    local ax, az, u, v, w = point(edge[#edge])
    for _, p in ipairs(edge) do
        local bx, bz, l, h, d = point(p)
        if crown then
            k:tri(ax,0,az, bx,0,bz, l,h,d, tint)
            k:tri(ax,0,az, l,h,d, u,v,w, tint)
            k:tri(x,height,z, u,v,w, l,h,d, crown)
        else
            k:tri(x,height,z, ax,0,az, bx,0,bz, tint)
        end
        ax, az, u, v, w = bx, bz, l, h, d
    end
end

local flake = {{-0.98,-0.17,0.74}, {-0.41,0.64,0.94}, {0.35,0.57,0.9}, {0.93,-0.23,0.73}, {-0.08,-0.71,0.6}}

-- Only fragments at least 40 mm across have room for a separate beveled shoulder.
function Seam.chip(k, x, z, radius, height, color, turn)
    local tint = Materials.concrete + color
    local crown = radius >= 0.02 and tint
    if not crown then
        tint = blend(k, tint, tint+0x100f09, tint, tint)
        height = math.min(height,radius*0.5)
    end
    mound(k, flake, x, z, radius, height, tint, crown, turn)
end

local pad = {
    {-0.96,0.1,0.37}, {-0.61,0.42,0.69}, {-0.27,0.34,0.87}, {0.17,0.52,0.48}, {0.54,0.39,0.57},
    {0.91,0.07,0.59}, {0.73,-0.24,0.71}, {0.19,-0.45,0.83}, {-0.39,-0.38,0.77}, {-0.84,-0.23,0.58},
}
function Seam.moss(k, x, z, radius, height, color, turn)
    local tint = Materials.grass + color
    mound(k, pad, x, z, radius, height, tint, tint+0x0e0d05, turn)
end

-- A narrow triangular section follows the bend from the rooted base to a pointed tip.
local ridge = {{-1,0}, {0,0.74}, {1,0}, {-1,0}}
function Seam.blade(k, x, z, dx, height, reach, color)
    local a, b, c, r = x, 0, z, 0.006
    local tint = color
    for i, width in ipairs({0.009,0.007,0}) do
        local t = i/3
        local u, v, w = x+dx*t*t, height*t*(1.82-0.82*t), z+reach*t*t
        local top = tint + 0x0d0b06
        local low = blend(k, tint, tint, tint, top)
        local high = blend(k, tint, tint, top, top)
        for j = 1, 3 do
            local l, h = ridge[j], ridge[j+1]
            local ax, az, bx, bz = a+l[1]*r, c+l[2]*r, u+h[1]*width, w+h[2]*width
            k:tri(ax,b,az, a+h[1]*r,b,c+h[2]*r, bx,v,bz, low)
            if width > 0 then k:tri(ax,b,az, bx,v,bz, u+l[1]*width,v,w+l[2]*width, high) end
        end
        a, b, c, r, tint = u, v, w, width, top
    end
end

-- Each plantain leaf opens along a pale midrib and curls down at the tip.
function Seam.plantain(k, dx, dz, height, width, tint)
    local f = width/math.sqrt(dx*dx+dz*dz)
    local x, z = -dz*f, dx*f
    local a, b, c = dx*0.55, height, 0.027+dz*0.55
    local u, v, w = dx, height*0.79, 0.027+dz
    local root, rib, tip = tint-0x1b180d, tint+0x201c09, tint+0x15120a
    k:tri(0,0,0.027, a+x,b-0.007,c+z, a,b,c, blend(k, tint, root, tint, rib))
    k:tri(a,b,c, a+x,b-0.007,c+z, u,v,w, blend(k, tint, rib, tint, tip))
    k:tri(a,b,c, a-x,b-0.007,c-z, 0,0,0.027, blend(k, tint, rib, tint, root))
    k:tri(u,v,w, a-x,b-0.007,c-z, a,b,c, blend(k, tint, tip, tint, rib))
    k:tri(0,0,0.027, a-x,b-0.007,c-z, a+x,b-0.007,c+z, blend(k, tint, root, tint, tint))
    k:tri(a+x,b-0.007,c+z, a-x,b-0.007,c-z, u,v,w, blend(k, tint, tint, tint, tip))
end

return Seam
