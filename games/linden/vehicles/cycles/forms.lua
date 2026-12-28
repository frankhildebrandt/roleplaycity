local quad = require("games.linden.vehicles.surfaces").quad
local sin, cos, pi = math.sin, math.cos, math.pi
local Forms = {}

local function cap(g, row, reverse, color)
    local a = row[1]
    for i = 2, #row - 1 do
        local b, c = row[i], row[i+1]
        if reverse then b, c = c, b end
        g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color)
    end
end

-- Join bevelled cross sections in increasing Z order. Rows give Z, half-width, bottom and top.
function Forms.hull(g, rows, color, underside)
    local last
    for _, section in ipairs(rows) do
        local z, w, low, high, coat = unpack(section)
        local h = high - low
        local row = {
            {-0.68*w,low,z}, {0.68*w,low,z}, {w,low+0.24*h,z}, {w,high-0.31*h,z},
            {0.73*w,high,z}, {-0.73*w,high,z}, {-w,high-0.31*h,z}, {-w,low+0.24*h,z},
        }
        if last then
            for i = 1, 8 do
                local j = i%8 + 1
                local shade = (i <= 2 or i == 8) and underside or coat or color
                quad(g, last[i], last[j], row[j], row[i], shade)
            end
        else
            cap(g, row, true, color)
        end
        last = row
    end
    cap(g, last, false, rows[#rows][5] or color)
end

-- Leave out the collapsed half of a quad where the profile meets the axis.
local function strip(g, a, b, c, d, color)
    if a ~= b then g:triangle(a[1],a[2],a[3], b[1],b[2],b[3], c[1],c[2],c[3], color) end
    if c ~= d then g:triangle(a[1],a[2],a[3], c[1],c[2],c[3], d[1],d[2],d[3], color) end
end

-- Each point gives X, radius, strip color and optionally a separate longitudinal radius.
function Forms.ring(g, n, profile, y, z, from, to)
    local last
    for i = 0, n do
        local a = (from or 0) + i*((to or 2*pi) - (from or 0))/n
        local row, c, s = {}, cos(a), sin(a)
        for j, p in ipairs(profile) do
            row[j] = last and p[2] == 0 and last[j] or {p[1], y + p[2]*c, z + (p[4] or p[2])*s}
        end
        if last then
            for j, p in ipairs(profile) do
                local k = j%#profile + 1
                strip(g, last[j], row[j], row[k], last[k], p[3])
            end
        elseif from then
            cap(g, row, false, profile[1][3])
        end
        last = row
    end
    if to then cap(g, last, true, profile[1][3]) end
end

-- Front mudguards share the steering pivot. Rear ones are fixed to the frame.
function Forms.guard(g, level, y, z, radius, width, from, to, paint)
    local r, w = radius, width
    local profile = {
        {-w,r,paint}, {-w*0.68,r+w*0.21,paint}, {w*0.68,r+w*0.21,paint},
        {w,r,paint}, {w,r-0.012,0x29343b}, {-w,r-0.012,paint},
    }
    Forms.ring(g, level == 0 and 14 or 6, profile, y, z, from, to)
end

return Forms
