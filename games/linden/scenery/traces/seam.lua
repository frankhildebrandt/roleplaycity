local Materials = require("games.linden.scenery.materials")
local Seam = {}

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

-- Break up a worn edge with chips on either surface. Leave the paving below the rain ripples.
function Seam.flecks(k, color, chips)
    for _, chip in ipairs(chips) do
        local x, y, r = unpack(chip)
        local h = r*0.47
        Seam.fold(k, y > 0 and 0.012 or 0.0075, color, {
            {y-h,x-r*0.59}, {y-h*0.33,x-r,x+r*0.41}, {y+h*0.58,x-r*0.63,x+r}, {y+h,x+r*0.19},
        })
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
        k:tri(ax,0,az, bx,0,bz, l,h,d, tint)
        k:tri(ax,0,az, l,h,d, u,v,w, tint)
        k:tri(x,height,z, u,v,w, l,h,d, crown)
        ax, az, u, v, w = bx, bz, l, h, d
    end
end

local flake = {{-0.98,-0.17,0.74}, {-0.41,0.64,0.94}, {0.35,0.57,0.9}, {0.93,-0.23,0.73}, {-0.08,-0.71,0.6}}
function Seam.chip(k, x, z, radius, height, color, turn)
    local tint = Materials.concrete + color
    mound(k, flake, x, z, radius, height, tint, tint, turn)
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
    local tint = Materials.grass + color
    for i, width in ipairs({0.009,0.007,0}) do
        local t = i/3
        local u, v, w = x+dx*t*t, height*t*(1.82-0.82*t), z+reach*t*t
        for j = 1, 3 do
            local l, h = ridge[j], ridge[j+1]
            local ax, az, bx, bz = a+l[1]*r, c+l[2]*r, u+h[1]*width, w+h[2]*width
            k:tri(ax,b,az, a+h[1]*r,b,c+h[2]*r, bx,v,bz, tint)
            if width > 0 then k:tri(ax,b,az, bx,v,bz, u+l[1]*width,v,w+l[2]*width, tint) end
        end
        a, b, c, r = u, v, w, width
        tint = tint + 0x070603
    end
end

return Seam
