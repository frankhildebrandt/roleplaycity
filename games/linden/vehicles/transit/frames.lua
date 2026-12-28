local quad = require("games.linden.vehicles.surfaces").quad
local Frames = {}
local corners = {{1,1}, {-1,1}, {-1,-1}, {1,-1}}

local function triangle(g, a, b, c, color)
    g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
end

local function fill(g, path, color, reverse)
    for i = 2, #path-1 do
        local b, c = path[i], path[i+1]
        if reverse then b, c = c, b end
        triangle(g, path[1], b, c, color)
    end
end

-- A rounded rectangle in the local plane of a lamp or glass opening.
local function outline(w, h, radius, count, point)
    local path = {}
    for i, c in ipairs(corners) do
        local x, y = c[1]*(w-radius), c[2]*(h-radius)
        for j = 0, count do
            local a = (i-1+j/count)*math.pi/2
            path[#path+1] = point(x+radius*math.cos(a), y+radius*math.sin(a))
        end
    end
    return path
end

-- Keep the lens flat where the active lamp will sit. Recess the housing into the body.
function Frames.lens(g, x, y, z, w, h, r, color, depth, slope)
    local s = z < 0 and -1 or 1
    local function point(u, v)
        return {x+s*u, y+v+(slope or 0)*s*u, z}
    end
    local path = outline(w/2, h/2, r, depth and 4 or 3, point)
    fill(g, path, color)
    if not depth then return end
    local function back(p)
        return {p[1], p[2], z-s*depth}
    end
    local a = path[#path]
    for _, b in ipairs(path) do
        quad(g, a,back(a),back(b),b,color)
        a = b
    end
end

-- The pillars already form the straight sections of each side window.
local function cutout(g, w, h, r, count, point, color, border, back)
    local path = outline(w-border, h-border, r, count, point)
    local corner = point(w, -h)
    local a = path[#path]
    for i, b in ipairs(path) do
        if (i-1)%(count+1) == 0 then
            local c = corners[(i-1)/(count+1)+1]
            local nextCorner = point(c[1]*w, c[2]*h)
            if border > 0 then
                quad(g, corner,nextCorner,b,a,color)
                quad(g, back(corner),back(a),back(b),back(nextCorner),color)
            end
            corner = nextCorner
        else
            triangle(g, corner,b,a,color)
            if back then triangle(g, back(corner),back(a),back(b),color) end
        end
        if back then quad(g, a,b,back(b),back(a),color) end
        a = b
    end
end

-- Wind the seal around the empty aperture and return its inner edge into the cabin.
function Frames.window(g, bottom, top, inside, color, r, count)
    local x, y, z = unpack(bottom)
    local height = top[2]-y
    local s = z < 0 and -1 or 1
    local function point(u, v)
        local t = v/height+0.5
        return {s*u, y+t*height, z+(top[3]-z)*t}
    end
    local function back(p)
        return {p[1]*inside[1]/x, p[2], p[3]+inside[3]-z}
    end
    cutout(g, math.abs(x), height/2, r, count, point, color, 0.035, back)
end

function Frames.side(g, x, first, last, low, high, radius, color)
    local function point(u, v)
        return {x, (low+high)/2+v, (first+last)/2+(x < 0 and u or -u)}
    end
    cutout(g, (last-first)/2, (high-low)/2, radius, 4, point, color, 0)
end

-- Wrap a painted cowl around the two angled mirror panes.
function Frames.mirror(g, x, y, z, yaw, paint, trim)
    local c, s = math.cos(yaw), math.sin(yaw)
    local function ring(w, h, r, d, offset)
        return outline(w, h, r, 3, function(u, v)
            return {x+c*u+s*d, y+v+(offset or 0), z+c*d-s*u}
        end)
    end
    local rim = ring(0.091,0.202,0.046,0.048)
    local function layer(w, h, r, d, color)
        local nextRim = ring(w,h,r,d)
        for i = 1, #rim do
            local j = i%#rim+1
            quad(g, rim[i],nextRim[i],nextRim[j],rim[j],color)
        end
        rim = nextRim
    end
    fill(g, rim, trim)
    layer(0.091,0.202,0.046,-0.016,trim)
    layer(0.085,0.196,0.041,-0.045,paint)
    layer(0.071,0.182,0.031,-0.059,paint)
    layer(0.058,0.169,0.024,-0.062,paint)
    fill(g, rim, paint, true)
    fill(g, ring(0.079,0.135,0.034,0.053,0.055), 0x93afba)
    fill(g, ring(0.079,0.051,0.033,0.053,-0.139), 0x728a92)
end

return Frames
